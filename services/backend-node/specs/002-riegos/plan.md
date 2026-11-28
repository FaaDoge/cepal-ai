# Plan Técnico 002-riegos — Gestión de Turnos e Historial de Riego

- **Especificación asociada:** `specs/002-riegos/spec.md`
- **Cobertura:** Épica 3 (PB-11, PB-13, PB-14, PB-15, PB-16, PB-18, PB-19 / HU-08 a HU-14)
- **Rama Git sugerida:** `feat/backend-ep03-riegos` (creada desde `backend`)

---

## 1. Arquitectura, Archivos y Responsabilidades

| Archivo / Ruta | Responsabilidad |
|---|---|
| `prisma/schema.prisma` | Modelo `IrrigationShift` y enum `IrrigationStatus` (`SCHEDULED`, `ACTIVE`, `PAUSED`, `COMPLETED`), relación con `User`, `Zone` y `Lot`, e índice único `@@unique([userId, clientId])`. |
| `src/domain/irrigation.rules.ts` | **Funciones puras**: máquina de estados de riego, mapeo de estados a etiquetas en español (`Programado`, `Activo`, `En pausa`, `Finalizado`), validación de coherencia temporal (`completedAt >= startedAt`) y validación de lámina en `mm` al finalizar. |
| `src/schemas/irrigation.schema.ts` | Esquemas Zod para creación (`createIrrigationSchema`), transición de estado (`startIrrigationSchema`, `pauseIrrigationSchema`, `completeIrrigationSchema`) y filtros de consulta (`queryIrrigationSchema`). |
| `src/services/irrigation.service.ts` | Lógica de aplicación: verificación de propiedad de `zoneId` y `lotId`, creación idempotente por `clientId`, ejecución de transiciones de estado con bloqueo de turnos `COMPLETED` y consultas de estado actual e historial. |
| `src/controllers/irrigation.controller.ts` | Adaptador HTTP para creación, inicio, pausa, finalización, consulta de activos/estado actual e historial. |
| `src/routes/irrigation.routes.ts` | Definición de endpoints bajo `/api/v1/irrigations` protegidos por `authMiddleware` y documentados en OpenAPI. |
| `tests/unit/irrigation.rules.test.ts` | Pruebas unitarias exhaustivas de la máquina de estados, inmutabilidad y validaciones temporales/lámina. |
| `tests/integration/irrigations.test.ts` | Pruebas Supertest de ciclo completo (crear -> iniciar -> pausar -> reanudar -> finalizar), inmutabilidad de finalizados, no sobrescritura de historial e idempotencia por `clientId`. |

---

## 2. Modelo de Datos (Prisma) y Contratos HTTP

### Entidad `IrrigationShift` en `schema.prisma`
- **`IrrigationStatus` (Enum interno en inglés, expuesto con etiqueta en español):**
  - `SCHEDULED` ("Programado")
  - `ACTIVE` ("Activo")
  - `PAUSED` ("En pausa")
  - `COMPLETED` ("Finalizado")
- **Campos de `IrrigationShift`:**
  - `id` (UUID PK)
  - `clientId` (UUID — clave de idempotencia offline por agricultor)
  - `userId` (UUID FK -> `User`)
  - `zoneId` (UUID FK -> `Zone`)
  - `lotId` (UUID FK -> `Lot`)
  - `status` (`IrrigationStatus`, default `SCHEDULED`)
  - `waterDepthMm` (Float? — obligatorio > 0 cuando `status == COMPLETED`)
  - `scheduledAt` (DateTime?)
  - `startedAt` (DateTime?)
  - `pausedAt` (DateTime?)
  - `completedAt` (DateTime?)
  - `timezoneOffset` (String, default `"-04:00"` o zona reportada por cliente)
  - `notes` (String?)
  - `createdAt`, `updatedAt`
  - Restricción única: `@@unique([userId, clientId])`
  - Índices de consulta: `@@index([userId, status])`, `@@index([userId, zoneId, lotId, createdAt])`

### Endpoints REST (`/api/v1/irrigations`)
1. `POST /api/v1/irrigations` (Auth) -> `201 Created` / `200 OK` (idempotente). Crea turno en estado `Programado`, `Activo` o directamente `Finalizado` (si viene de carga offline completa).
2. `GET /api/v1/irrigations/current` (Auth) -> `200 OK`. Lista turnos en curso o pendientes (`Activo`, `En pausa`, `Programado`) del agricultor (`PB-18`).
3. `GET /api/v1/irrigations/history` (Auth) -> `200 OK`. Lista historial inmutable de turnos (filtrable por `zoneId`, `lotId`, `status`, `from`, `to`) ordenado del más reciente al más antiguo (`PB-19`).
4. `PATCH /api/v1/irrigations/:id/start` (Auth) -> `200 OK`. Transiciona de `Programado` o `En pausa` a `Activo` (`PB-13`).
5. `PATCH /api/v1/irrigations/:id/pause` (Auth) -> `200 OK`. Transiciona de `Activo` a `En pausa` (`PB-14`).
6. `PATCH /api/v1/irrigations/:id/complete` (Auth) -> `200 OK`. Transiciona de `Activo` o `En pausa` a `Finalizado`, registrando/confirmando `waterDepthMm` (`PB-15`, `PB-16`).

---

## 3. Funciones Puras y Lógica de Dominio (`src/domain/irrigation.rules.ts`)

1. `validateStateTransition(currentStatus: IrrigationStatus, action: 'START' | 'PAUSE' | 'COMPLETE'): TransitionResult`
   - Verifica si la acción es legal desde el estado actual.
   - Si `currentStatus === 'COMPLETED'`, retorna error de inmutabilidad (`"Un turno de riego finalizado es inmutable y no puede modificarse"`).
   - Si `action === 'PAUSE'` y `currentStatus !== 'ACTIVE'`, retorna error (`"Solo se puede pausar un turno de riego que esté activo"`).
   - Si `action === 'COMPLETE'` y `currentStatus === 'SCHEDULED'`, retorna error (`"No se puede finalizar un turno programado que no ha sido iniciado"`).
2. `validateCompletionRequirements(waterDepthMm?: number | null, startedAt?: Date | null, completedAt?: Date | null): void`
   - Exige `waterDepthMm != null && waterDepthMm > 0` (`RF-09`, `RF-10`).
   - Exige que si existen `startedAt` y `completedAt`, `completedAt.getTime() >= startedAt.getTime()`.
3. `mapStatusToSpanishLabel(status: IrrigationStatus): 'Programado' | 'Activo' | 'En pausa' | 'Finalizado'`
   - Garantiza que la respuesta JSON exponga siempre tanto el código técnico como la etiqueta exacta requerida por las vistas (`statusLabel`).

---

## 4. Algoritmos en Pseudocódigo

### Algoritmo 1: Creación Idempotente de Turno de Riego (`RF-01` a `RF-04`, `RF-12`)
```text
FUNCIÓN createIrrigationShift(userId, payload):
  // 1. Verificar idempotencia por clientId
  existing = IrrigationRepository.findByUserAndClientId(userId, payload.clientId)
  SI existing != NULO ENTONCES
    RETORNAR { shift: formatShift(existing), isIdempotentHit: VERDADERO }
  FIN SI

  // 2. Verificar que zoneId y lotId existan y pertenezcan al agricultor
  lot = LotRepository.findFirst({ where: { id: payload.lotId, zoneId: payload.zoneId, userId: userId } })
  SI lot == NULO ENTONCES
    LANZAR NotFoundError("La zona o lote indicado no existe o no pertenece al usuario")
  FIN SI

  // 3. Si el turno viene ya como COMPLETED (creado y cerrado offline), validar requisitos de cierre
  initialStatus = payload.status ?? "SCHEDULED"
  SI initialStatus == "COMPLETED" ENTONCES
    validateCompletionRequirements(payload.waterDepthMm, payload.startedAt, payload.completedAt)
  FIN SI

  // 4. Insertar nuevo registro (NUNCA sobrescribe turnos anteriores del lote)
  shift = IrrigationRepository.create({
    userId,
    clientId: payload.clientId,
    zoneId: payload.zoneId,
    lotId: payload.lotId,
    status: initialStatus,
    waterDepthMm: payload.waterDepthMm,
    scheduledAt: payload.scheduledAt ?? AHORA_UTC(),
    startedAt: initialStatus == "ACTIVE" ? (payload.startedAt ?? AHORA_UTC()) : payload.startedAt,
    completedAt: initialStatus == "COMPLETED" ? (payload.completedAt ?? AHORA_UTC()) : NULO,
    timezoneOffset: payload.timezoneOffset ?? "-04:00",
    notes: payload.notes
  })

  RETORNAR { shift: formatShift(shift), isIdempotentHit: FALSO }
FIN FUNCIÓN
```

### Algoritmo 2: Transición de Estado con Protección de Inmutabilidad (`RF-05` a `RF-11`)
```text
FUNCIÓN transitionIrrigationShift(userId, shiftId, action, payload):
  shift = IrrigationRepository.findFirst({ where: { id: shiftId, userId: userId } })
  SI shift == NULO ENTONCES
    LANZAR NotFoundError("El turno de riego no fue encontrado")
  FIN SI

  // 1. Validar máquina de estados e inmutabilidad
  validateStateTransition(shift.status, action)

  // 2. Preparar campos según acción
  SEGÚN action:
    CASO "START":
      nextStatus = "ACTIVE"
      startedAt = shift.startedAt ?? payload.timestamp ?? AHORA_UTC()
    CASO "PAUSE":
      nextStatus = "PAUSED"
      pausedAt = payload.timestamp ?? AHORA_UTC()
    CASO "COMPLETE":
      nextStatus = "COMPLETED"
      finalWaterMm = payload.waterDepthMm ?? shift.waterDepthMm
      completedAt = payload.timestamp ?? AHORA_UTC()
      validateCompletionRequirements(finalWaterMm, shift.startedAt, completedAt)
  FIN SEGÚN

  updated = IrrigationRepository.update(shift.id, { status: nextStatus, ...camposActualizados })
  RETORNAR formatShift(updated)
FIN FUNCIÓN
```

---

## 5. Decisiones Técnicas y Alternativas Descartadas

1. **Máquina de estados explícita en capa de dominio vs. Actualización libre de campo `status` en un `PUT /irrigations/:id`:**
   - *Decisión:* Endpoints de acción específicos (`/start`, `/pause`, `/complete`) gobernados por una función pura `validateStateTransition`.
   - *Alternativa descartada:* Un único endpoint `PATCH /irrigations/:id` que acepte cualquier valor de `status` sin validar el estado previo.
   - *Justificación:* Garantiza que un turno `Finalizado` jamás pueda reabrirse ni sobrescribirse (`RF-11`) y asegura que al finalizar siempre quede registrada la lámina en `mm` y la fecha de cierre.
2. **Soporte de alta directa en estado `COMPLETED` en `POST /irrigations` vs. Obligar siempre a 3 llamadas secuenciales:**
   - *Decisión:* Permitir que `POST /irrigations` reciba un turno ya completado siempre que cumpla `validateCompletionRequirements`.
   - *Alternativa descartada:* Forzar al cliente offline a reproducir `POST` -> `PATCH /start` -> `PATCH /complete` al reconectarse.
   - *Justificación:* Si el agricultor estuvo sin señal toda la mañana, creó el riego, lo inició y lo terminó en su teléfono, al recuperar señal puede sincronizar el turno consolidado en una sola operación atómica e idempotente.

---

## 6. Estrategia de Tests (Vitest + Supertest)

- **Tests Unitarios (`tests/unit/irrigation.rules.test.ts`):**
  - Transiciones válidas: `SCHEDULED -> ACTIVE`, `ACTIVE -> PAUSED`, `PAUSED -> ACTIVE`, `ACTIVE -> COMPLETED`, `PAUSED -> COMPLETED`.
  - Transiciones inválidas: cualquier acción desde `COMPLETED` lanza error de inmutabilidad; `SCHEDULED -> PAUSED` y `SCHEDULED -> COMPLETED` lanzan error de transición.
  - Validación de lámina: `waterDepthMm <= 0` o ausente al finalizar lanza error; `completedAt < startedAt` lanza error.
- **Tests de Integración (`tests/integration/irrigations.test.ts`):**
  - Crear turno programado (`201`), iniciarlo (`200`, estado `Activo`), pausarlo (`200`, estado `En pausa`), reanudarlo (`200`, estado `Activo`) y finalizarlo con `waterDepthMm: 35.5` (`200`, estado `Finalizado`).
  - Intentar pausar o modificar un turno ya `Finalizado` devuelve `409 Conflict`.
  - Crear múltiples turnos para el mismo cuartel y lote verifica que `GET /api/v1/irrigations/history` conserva todos los registros históricos sin sobrescribir (`PB-19`).
  - Verificar que `GET /api/v1/irrigations/current` retorna solo turnos `Programado`, `Activo` y `En pausa` (`PB-18`).
  - Aislar por agricultor: intentar iniciar o consultar un turno de otro agricultor devuelve `404`.
