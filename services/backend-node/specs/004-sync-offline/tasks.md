# Tareas de Implementación 004-sync-offline — Sincronización Offline-First por Lotes

- **Especificación:** `specs/004-sync-offline/spec.md`
- **Plan Técnico:** `specs/004-sync-offline/plan.md`
- **Rama de trabajo:** `feat/backend-ep05-sync-offline` (creada desde `backend` según `GIT.md`)

---

## Lista de Tareas (Ordenadas por Dependencia)

- [ ] **T01 — Implementar funciones puras de resolución de referencias offline y resumen de lotes**
  - **Trazabilidad:** `RF-01`, `RF-02`, `RF-03`, `RF-07`, `HU-22`, `HU-25`, `HU-28`.
  - **Descripción:** Crear `src/domain/sync.rules.ts` con las funciones puras `resolveParentIds` (mapeo `zoneClientId`/`lotClientId` -> `serverId` y lote por defecto), `computeSyncSummary` y `partitionKnownAndPendingClientIds`, junto con sus pruebas unitarias en `tests/unit/sync.rules.test.ts`.
  - **Hecho cuando:** `npm test tests/unit/sync.rules.test.ts` pasa al 100% en verde.

- [ ] **T02 — Definir esquemas Zod para verificación de pendientes (`check`), lote (`batch`) y descarga (`pull`)**
  - **Trazabilidad:** `RF-01`, `RF-02`, `RF-08`, `RNF-02`, `HU-22` a `HU-29`.
  - **Descripción:** Crear `src/schemas/sync.schema.ts` con `syncCheckSchema` (array de UUIDs), `syncBatchSchema` (validación estructural del contenedor por lotes permitiendo validación por ítem dentro del servicio para no abortar el lote entero si un ítem es inválido) y `syncPullQuerySchema` (`since` ISO opcional).
  - **Hecho cuando:** Los esquemas validan correctamente la estructura del lote y permiten aislar errores por ítem individual.

- [ ] **T03 — Implementar método de avance de estado idempotente para riegos en sincronización offline**
  - **Trazabilidad:** `RF-05`, `HU-23`, `HU-26`.
  - **Descripción:** Añadir en `src/services/irrigation.service.ts` el soporte `upsertFromOfflineSync` para que, si llega un `clientId` de riego ya existente en estado `Programado` o `Activo` y el lote offline trae su evolución a `Activo` o `Finalizado`, aplique la transición válida y devuelva `updated`, o `idempotent_already_synced` si ya estaba en ese estado.
  - **Hecho cuando:** Un turno creado previamente puede avanzar a `Finalizado` vía batch sync sin duplicar fila y respetando la inmutabilidad si ya estaba `Finalizado`.

- [ ] **T04 — Implementar servicio orquestador de sincronización (`check`, `batch` y `pull`)**
  - **Trazabilidad:** `RF-01` a `RF-08`, `RNF-01`, `RNF-03`, `HU-22` a `HU-29`.
  - **Descripción:** Crear `src/services/sync.service.ts` implementando `checkPendingClientIds`, `processBatchSync` (ejecución jerárquica `zones -> lots -> irrigations -> phytosanitary` con aislamiento `try/catch` por ítem y logging en Pino) y `pullConsolidatedState` filtrado por `userId` y `since`.
  - **Hecho cuando:** El servicio procesa lotes mixtos sin perder ítems válidos cuando uno falla y resuelve referencias cruzadas en una sola llamada.

- [ ] **T05 — Implementar controlador, rutas Express y documentación Swagger de Sincronización**
  - **Trazabilidad:** `RF-01` a `RF-08`, `HU-22` a `HU-29`.
  - **Descripción:** Crear `src/controllers/sync.controller.ts` y `src/routes/sync.routes.ts` exponiendo `POST /api/v1/sync/check`, `POST /api/v1/sync/batch` y `GET /api/v1/sync/pull` protegidos por `authMiddleware`.
  - **Hecho cuando:** Los 3 endpoints están montados en `src/app.ts` y documentados en OpenAPI (`/api/docs`).

- [ ] **T06 — Escribir pruebas de integración para Sincronización Offline por Lotes y Tolerancia a Fallos**
  - **Trazabilidad:** `RF-01` a `RF-08`, `RNF-01` a `RNF-03`, `HU-22` a `HU-29`.
  - **Descripción:** Crear `tests/integration/sync.test.ts` con Supertest probando: verificación de pendientes (`/sync/check`), lote encadenado creando zona + riego + evaluación fitosanitaria offline de una vez (`/sync/batch`), reintento idempotente del lote completo con cero duplicados, lote con un ítem defectuoso que guarda los válidos y reporta el fallido sin pérdida de datos, y descarga incremental (`/sync/pull`).
  - **Hecho cuando:** `npm test` pasa al 100% en verde en todo el proyecto y se actualiza `MEMORY.md`.
