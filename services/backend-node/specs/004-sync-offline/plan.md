# Plan Técnico 004-sync-offline — Sincronización Offline-First por Lotes e Idempotencia

- **Especificación asociada:** `specs/004-sync-offline/spec.md`
- **Cobertura:** Épica 5 (PB-29 a PB-36 / HU-22 a HU-29)
- **Rama Git sugerida:** `feat/backend-ep05-sync-offline` (creada desde `backend`)

---

## 1. Arquitectura, Archivos y Responsabilidades

| Archivo / Ruta | Responsabilidad |
|---|---|
| `src/domain/sync.rules.ts` | **Funciones puras**: ordenamiento topológico/jerárquico del lote (`zones -> lots -> irrigations -> phytosanitary`), resolución de referencias cruzadas entre `clientId` y `serverId` dentro del mismo batch, y agregación de contadores del reporte (`createdCount`, `alreadySyncedCount`, `updatedCount`, `failedCount`). |
| `src/schemas/sync.schema.ts` | Esquemas Zod para `syncCheckSchema` (lista de `clientIds`), `syncBatchSchema` (arrays opcionales de `zones`, `lots`, `irrigations`, `phytosanitary`) y `syncPullQuerySchema` (`since` ISO timestamp opcional). |
| `src/services/sync.service.ts` | Orquestador de sincronización que reutiliza la lógica de dominio/servicios de Zonas, Riegos y Fitosanitario ejecutando cada ítem en un bloque `try/catch` aislado (savepoint/transacción por ítem) para garantizar tolerancia a fallos parciales (`RF-06`). |
| `src/controllers/sync.controller.ts` | Adaptador HTTP para `POST /api/v1/sync/check`, `POST /api/v1/sync/batch` y `GET /api/v1/sync/pull`. |
| `src/routes/sync.routes.ts` | Declaración de rutas bajo `/api/v1/sync` protegidas con `authMiddleware` y documentadas en OpenAPI. |
| `tests/unit/sync.rules.test.ts` | Pruebas unitarias de funciones puras de resolución de `clientId -> serverId`, clasificación de pendientes y cálculo de resumen de sincronización. |
| `tests/integration/sync.test.ts` | Pruebas Supertest de sincronización en lote mixto, creación encadenada (zona + riego + evaluación offline en un solo batch), reintento 100% idempotente, lote con 1 ítem inválido y N válidos (éxito parcial sin pérdida de datos) y pull incremental (`since`). |

---

## 2. Contratos HTTP y Estructuras de Datos

### Endpoints REST (`/api/v1/sync`)
1. **`POST /api/v1/sync/check` (Auth) — Identificación de pendientes (`PB-29`)**
   - *Entrada:* `{ clientIds: string[] }`
   - *Salida (`200 OK`):*
     ```json
     {
       "synced": [{ "clientId": "uuid-1", "serverId": "srv-uuid-1", "entity": "irrigation" }],
       "pendingClientIds": ["uuid-2", "uuid-3"]
     }
     ```
2. **`POST /api/v1/sync/batch` (Auth) — Sincronización por lotes tolerante a fallos (`PB-30` a `PB-35`)**
   - *Entrada:*
     ```json
     {
       "zones": [ /* items CreateZoneDTO */ ],
       "lots": [ /* items CreateLotDTO (pueden referenciar zoneId o zoneClientId) */ ],
       "irrigations": [ /* items CreateIrrigationDTO (pueden referenciar zoneId/lotId o zoneClientId/lotClientId) */ ],
       "phytosanitary": [ /* items CreateEvaluationDTO (pueden referenciar zoneId/lotId o zoneClientId/lotClientId) */ ]
     }
     ```
   - *Salida (`200 OK`):*
     ```json
     {
       "summary": {
         "totalReceived": 4,
         "createdCount": 2,
         "updatedCount": 0,
         "alreadySyncedCount": 1,
         "failedCount": 1
       },
       "results": {
         "zones": [{ "clientId": "...", "serverId": "...", "status": "created" }],
         "lots": [],
         "irrigations": [{ "clientId": "...", "serverId": "...", "status": "idempotent_already_synced" }],
         "phytosanitary": [
           { "clientId": "...", "serverId": "...", "status": "created" },
           { "clientId": "...", "serverId": null, "status": "failed", "error": "El porcentaje de confianza debe estar entre 0 y 100" }
         ]
       }
     }
     ```
3. **`GET /api/v1/sync/pull?since=2026-11-28T00:00:00.000Z` (Auth) — Descarga consolidada (`PB-36`)**
   - *Salida (`200 OK`):* `{ serverTimestamp, zones, irrigations, phytosanitary }` filtrados por `userId` y `updatedAt >= since` (si se provee `since`).

---

## 3. Funciones Puras y Lógica de Dominio (`src/domain/sync.rules.ts`)

1. `resolveParentIds(item: { zoneId?: string; lotId?: string; zoneClientId?: string; lotClientId?: string }, clientToServerMap: Map<string, { serverId: string; defaultLotId?: string }>): ResolvedIds`
   - Si el ítem trae `zoneId` y `lotId` directos, los usa.
   - Si el ítem fue creado 100% offline sobre una zona creada también offline en el mismo lote, busca `zoneClientId` y `lotClientId` en `clientToServerMap`. Si solo especificó `zoneClientId` sin lote, utiliza el `defaultLotId` de esa zona recién creada (`RF-03`).
2. `computeSyncSummary(results: SyncItemResult[]): SyncSummary`
   - Función pura que totaliza `totalReceived`, `createdCount`, `updatedCount`, `alreadySyncedCount` y `failedCount`.
3. `partitionKnownAndPendingClientIds(candidateClientIds: string[], existingMap: Map<string, { serverId: string; entity: string }>): SyncCheckResult`
   - Clasifica de forma determinística qué UUIDs ya están en servidor y cuáles siguen pendientes (`RF-01`).

---

## 4. Algoritmos en Pseudocódigo

### Algoritmo 1: Procesamiento de Lote por Niveles con Aislamiento de Errores por Ítem (`RF-02` a `RF-07`)
```text
FUNCIÓN processSyncBatch(userId, batch):
  clientToServerMap = NUEVO Mapa()
  // Pre-cargar mapeo de zonas y lotes existentes del agricultor para resolver clientIds previos
  para cada z en ZoneRepository.findAllByUser(userId):
    clientToServerMap.set(z.clientId, { serverId: z.id, defaultLotId: z.lots[0]?.id })
  para cada l en LotRepository.findAllByUser(userId):
    clientToServerMap.set(l.clientId, { serverId: l.id })

  results = { zones: [], lots: [], irrigations: [], phytosanitary: [] }

  // NIVEL 1: Procesar Zonas
  PARA CADA rawZone EN (batch.zones ?? []):
    INTENTAR:
      validZone = validateZod(createZoneSchema, rawZone)
      { zone, isIdempotentHit } = ZoneService.createZoneIdempotent(userId, validZone)
      clientToServerMap.set(zone.clientId, { serverId: zone.id, defaultLotId: zone.lots[0]?.id })
      results.zones.push({
        clientId: zone.clientId,
        serverId: zone.id,
        status: isIdempotentHit ? "idempotent_already_synced" : "created"
      })
    CAPTURAR error:
      results.zones.push({ clientId: rawZone.clientId, serverId: NULO, status: "failed", error: error.message })
    FIN INTENTAR
  FIN PARA

  // NIVEL 2: Procesar Lotes adicionales
  PARA CADA rawLot EN (batch.lots ?? []):
    INTENTAR:
      resolvedZoneId = rawLot.zoneId ?? clientToServerMap.get(rawLot.zoneClientId)?.serverId
      { lot, isIdempotentHit } = ZoneService.createLotIdempotent(userId, resolvedZoneId, rawLot)
      clientToServerMap.set(lot.clientId, { serverId: lot.id })
      results.lots.push({
        clientId: lot.clientId,
        serverId: lot.id,
        status: isIdempotentHit ? "idempotent_already_synced" : "created"
      })
    CAPTURAR error:
      results.lots.push({ clientId: rawLot.clientId, serverId: NULO, status: "failed", error: error.message })
    FIN INTENTAR
  FIN PARA

  // NIVEL 3: Procesar Turnos de Riego (alta o avance de estado idempotente)
  PARA CADA rawShift EN (batch.irrigations ?? []):
    INTENTAR:
      ids = resolveParentIds(rawShift, clientToServerMap)
      { shift, syncStatus } = IrrigationService.upsertFromOfflineSync(userId, { ...rawShift, ...ids })
      results.irrigations.push({ clientId: rawShift.clientId, serverId: shift.id, status: syncStatus })
    CAPTURAR error:
      results.irrigations.push({ clientId: rawShift.clientId, serverId: NULO, status: "failed", error: error.message })
    FIN INTENTAR
  FIN PARA

  // NIVEL 4: Procesar Evaluaciones Fitosanitarias
  PARA CADA rawEval EN (batch.phytosanitary ?? []):
    INTENTAR:
      ids = resolveParentIds(rawEval, clientToServerMap)
      { evaluation, isIdempotentHit } = PhytosanitaryService.recordEvaluation(userId, { ...rawEval, ...ids })
      results.phytosanitary.push({
        clientId: rawEval.clientId,
        serverId: evaluation.id,
        status: isIdempotentHit ? "idempotent_already_synced" : "created"
      })
    CAPTURAR error:
      results.phytosanitary.push({ clientId: rawEval.clientId, serverId: NULO, status: "failed", error: error.message })
    FIN INTENTAR
  FIN PARA

  summary = computeSyncSummary(concatenarTodos(results))
  Logger.info({ userId, summary }, "Sincronización por lotes completada")
  RETORNAR { summary, results }
FIN FUNCIÓN
```

---

## 5. Decisiones Técnicas y Alternativas Descartadas

1. **Aislamiento transaccional por ítem (Éxito Parcial Seguro) vs. Transacción global Todo-o-Nada para el batch entero:**
   - *Decisión:* Ejecutar cada ítem del batch en su propia unidad atómica (`try/catch` individual) devolviendo el estado por cada `clientId`.
   - *Alternativa descartada:* Envolver todo el `POST /api/v1/sync/batch` en un único `prisma.$transaction` global que haga rollback de 50 registros de campo si el registro #51 tiene un dato fuera de rango.
   - *Justificación:* Cumple directamente el requisito de "manejo seguro de errores sin pérdida de datos" (`PB-34`, `RF-06`). Si un registro tiene un error, los otros 49 quedan a salvo en el servidor y el cliente recibe información exacta de cuál falló.
2. **Resolución automática de `zoneClientId` / `lotClientId` en el mismo lote vs. Exigir sincronizar zonas primero en otra petición:**
   - *Decisión:* Construir un mapa `clientToServerMap` en memoria durante el procesamiento ordenado (`zones -> lots -> irrigations -> phytosanitary`).
   - *Alternativa descartada:* Rechazar riegos si no traen el `zoneId` generado previamente por el servidor.
   - *Justificación:* Permite al agricultor crear una zona nueva y regarla estando 100% offline, y sincronizar todo con un solo clic al recuperar cobertura.

---

## 6. Estrategia de Tests (Vitest + Supertest)

- **Tests Unitarios (`tests/unit/sync.rules.test.ts`):**
  - `resolveParentIds`: resuelve correctamente `zoneClientId` hacia `serverId` y asigna `defaultLotId` cuando el ítem offline solo referenció la zona.
  - `computeSyncSummary`: suma con exactitud `created`, `updated`, `idempotent_already_synced` y `failed`.
  - `partitionKnownAndPendingClientIds`: separa correctamente UUIDs ya sincronizados de los pendientes.
- **Tests de Integración (`tests/integration/sync.test.ts`):**
  - **Batch encadenado offline:** Enviar en un único `POST /api/v1/sync/batch` 1 zona nueva, 2 turnos de riego y 2 evaluaciones fitosanitarias referenciando la zona por `zoneClientId` -> Todos se crean (`createdCount: 5`, `failedCount: 0`).
  - **Idempotencia total ante reintento:** Reenviar exactamente el mismo payload de batch -> `createdCount: 0`, `alreadySyncedCount: 5`, y el conteo en base de datos permanece intacto (cero duplicados).
  - **Tolerancia a fallos parciales:** Enviar un batch con 2 riegos válidos y 1 evaluación con `confidencePct: 150` (inválido) -> Los 2 riegos se guardan (`createdCount: 2`) y la evaluación se reporta en `results.phytosanitary` con `status: "failed"` y mensaje en español (`failedCount: 1`).
  - **Check de pendientes (`POST /api/v1/sync/check`):** Enviar 3 `clientIds` (2 ya guardados y 1 nuevo) -> Retorna los 2 en `synced` y el nuevo en `pendingClientIds`.
  - **Pull incremental (`GET /api/v1/sync/pull`):** Retorna únicamente los registros del agricultor autenticado.
