# Tareas de Implementación 002-riegos — Gestión de Turnos e Historial de Riego

- **Especificación:** `specs/002-riegos/spec.md`
- **Plan Técnico:** `specs/002-riegos/plan.md`
- **Rama de trabajo:** `feat/backend-ep03-riegos` (creada desde `backend` según `GIT.md`)

---

## Lista de Tareas (Ordenadas por Dependencia)

- [ ] **T01 — Extender esquema Prisma con el modelo `IrrigationShift` y enum `IrrigationStatus`**
  - **Trazabilidad:** `RF-01`, `RF-02`, `RF-12`, `RNF-01`, `HU-08`, `HU-12`.
  - **Descripción:** Agregar el enum `IrrigationStatus` (`SCHEDULED`, `ACTIVE`, `PAUSED`, `COMPLETED`) y el modelo `IrrigationShift` en `prisma/schema.prisma` con relaciones a `User`, `Zone` y `Lot`, restricción única `@@unique([userId, clientId])` y campos de marcas de tiempo UTC + `timezoneOffset` y `waterDepthMm`.
  - **Hecho cuando:** `npx prisma validate` y `npx prisma generate` se ejecutan sin errores.

- [ ] **T02 — Implementar funciones puras de máquina de estados y validación de riego**
  - **Trazabilidad:** `RF-05` a `RF-11`, `RNF-03`, `HU-09` a `HU-12`.
  - **Descripción:** Crear `src/domain/irrigation.rules.ts` con las funciones puras `validateStateTransition`, `validateCompletionRequirements` y `mapStatusToSpanishLabel` (`Programado`, `Activo`, `En pausa`, `Finalizado`), junto con su suite unitaria en `tests/unit/irrigation.rules.test.ts`.
  - **Hecho cuando:** `npm test tests/unit/irrigation.rules.test.ts` pasa al 100% cubriendo todas las transiciones válidas, bloqueos de inmutabilidad de turnos finalizados y validación de lámina en `mm`.

- [ ] **T03 — Definir esquemas Zod para creación, transiciones y filtros de riego**
  - **Trazabilidad:** `RF-01`, `RF-08`, `RF-09`, `RF-10`, `RNF-01`, `RNF-03`.
  - **Descripción:** Crear `src/schemas/irrigation.schema.ts` con `createIrrigationSchema` (validando `clientId`, `zoneId`, `lotId`, `waterDepthMm` positivo opcional/obligatorio según estado y fechas ISO), `startIrrigationSchema`, `pauseIrrigationSchema`, `completeIrrigationSchema` y `queryIrrigationSchema`.
  - **Hecho cuando:** Los esquemas rechazan láminas `<= 0` y UUIDs malformados con mensajes descriptivos en español.

- [ ] **T04 — Implementar servicio de riegos (creación idempotente, transiciones e inmutabilidad)**
  - **Trazabilidad:** `RF-01` a `RF-12`, `HU-08` a `HU-12`.
  - **Descripción:** Crear `src/services/irrigation.service.ts` implementando la verificación de pertenencia de zona y lote al agricultor, alta idempotente por `(userId, clientId)`, transiciones de estado (`start`, `pause`, `complete`) sin sobrescribir turnos previos y bloqueo estricto de edición sobre turnos `COMPLETED`.
  - **Hecho cuando:** El servicio compila con tipado estricto sin `any` y maneja todos los errores de dominio (`400`, `404`, `409`).

- [ ] **T05 — Implementar consultas de estado actual (`Activo`/`Programado`/`En pausa`) e historial de riegos**
  - **Trazabilidad:** `RF-13`, `RF-14`, `HU-13`, `HU-14`.
  - **Descripción:** Agregar en `src/services/irrigation.service.ts` los métodos `getCurrentShifts(userId, filters)` y `getIrrigationHistory(userId, filters)` incluyendo datos de zona y lote asociados y etiquetas de estado en español.
  - **Hecho cuando:** Las consultas filtran estrictamente por `userId` y ordenan cronológicamente sin mezclar datos de otros agricultores.

- [ ] **T06 — Implementar controlador, rutas Express y documentación Swagger de Riegos**
  - **Trazabilidad:** `RF-01` a `RF-14`, `HU-08` a `HU-14`.
  - **Descripción:** Crear `src/controllers/irrigation.controller.ts` y `src/routes/irrigation.routes.ts` exponiendo `POST /api/v1/irrigations`, `GET /api/v1/irrigations/current`, `GET /api/v1/irrigations/history`, `PATCH /api/v1/irrigations/:id/start`, `PATCH /api/v1/irrigations/:id/pause` y `PATCH /api/v1/irrigations/:id/complete`.
  - **Hecho cuando:** Las rutas están montadas en `src/app.ts`, protegidas por `authMiddleware` y registradas en OpenAPI.

- [ ] **T07 — Escribir pruebas de integración para ciclo de vida e historial de Riegos**
  - **Trazabilidad:** `RF-01` a `RF-14`, `RNF-01` a `RNF-03`, `HU-08` a `HU-14`.
  - **Descripción:** Crear `tests/integration/irrigations.test.ts` con Supertest verificando creación idempotente, flujo `Programado -> Activo -> En pausa -> Activo -> Finalizado`, rechazo `409` al intentar modificar un riego finalizado, preservación de múltiples riegos históricos en el mismo lote y aislamiento `404` entre agricultores.
  - **Hecho cuando:** `npm test` pasa en verde toda la suite y se registra el avance en `MEMORY.md`.
