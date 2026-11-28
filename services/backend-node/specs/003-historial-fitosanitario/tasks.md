# Tareas de Implementación 003-historial-fitosanitario — Historial de Evaluaciones Fitosanitarias

- **Especificación:** `specs/003-historial-fitosanitario/spec.md`
- **Plan Técnico:** `specs/003-historial-fitosanitario/plan.md`
- **Rama de trabajo:** `feat/backend-ep04-historial-fitosanitario` (creada desde `backend` según `GIT.md`)

---

## Lista de Tareas (Ordenadas por Dependencia)

- [ ] **T01 — Extender esquema Prisma con el modelo `PhytosanitaryEvaluation` y enum `RiskLevel`**
  - **Trazabilidad:** `RF-01`, `RF-02`, `RF-06`, `RF-07`, `RNF-02`, `RNF-03`, `HU-15` a `HU-20`.
  - **Descripción:** Agregar el enum `RiskLevel` (`LOW`, `MEDIUM`, `HIGH`, `CRITICAL`) y el modelo `PhytosanitaryEvaluation` en `prisma/schema.prisma`, con claves foráneas hacia `User`, `Zone` y `Lot`, restricción de idempotencia `@@unique([userId, clientId])` e índices de búsqueda por lote y fecha de evaluación (`evaluatedAt`).
  - **Hecho cuando:** `npx prisma validate` y `npx prisma generate` finalizan sin errores.

- [ ] **T02 — Implementar funciones puras de dominio y validación fitosanitaria**
  - **Trazabilidad:** `RF-04`, `RF-05`, `RNF-01`, `HU-17`, `HU-18`, `HU-19`.
  - **Descripción:** Crear `src/domain/phytosanitary.rules.ts` con `parseRiskLevelInput` (soporte bilingüe español/inglés), `mapRiskLevelToSpanish`, `normalizeConfidencePct` (`0..100`) y `buildDefaultVerdict`, junto con `tests/unit/phytosanitary.rules.test.ts`.
  - **Hecho cuando:** `npm test tests/unit/phytosanitary.rules.test.ts` pasa al 100% en verde.

- [ ] **T03 — Definir esquemas Zod para registro y consulta de evaluaciones fitosanitarias**
  - **Trazabilidad:** `RF-01`, `RF-04`, `RF-05`, `RF-06`, `HU-15` a `HU-21`.
  - **Descripción:** Crear `src/schemas/phytosanitary.schema.ts` validando `clientId` (UUID), `zoneId` (UUID), `lotId` (UUID), `diseaseName` (string no vacío), `confidencePct` (`0..100`), `riskLevel`, `verdict` opcional, `evaluatedAt` (ISO 8601) y filtros de listado.
  - **Hecho cuando:** Los esquemas Zod validan entradas válidas y emiten errores claros en español ante porcentajes o riesgos fuera de dominio.

- [ ] **T04 — Implementar servicio de historial fitosanitario (ingesta idempotente y consultas)**
  - **Trazabilidad:** `RF-01` a `RF-10`, `RNF-01`, `RNF-02`, `HU-15` a `HU-21`.
  - **Descripción:** Crear `src/services/phytosanitary.service.ts` con `createEvaluation` (verificación de propiedad de cuartel/lote, idempotencia por `clientId`, inserción append-only inmutable), `listEvaluations` (filtrado por `zoneId`, `lotId`, `riskLevel`, rango de fechas) y `getEvaluationById` (aislado por `userId`).
  - **Hecho cuando:** El servicio compila sin errores de tipos y garantiza que ninguna operación sobrescribe ni borra evaluaciones previas.

- [ ] **T05 — Implementar controlador, rutas Express y documentación Swagger Fitosanitaria**
  - **Trazabilidad:** `RF-01`, `RF-08`, `RF-09`, `HU-15`, `HU-21`.
  - **Descripción:** Crear `src/controllers/phytosanitary.controller.ts` y `src/routes/phytosanitary.routes.ts` exponiendo `POST /api/v1/phytosanitary`, `GET /api/v1/phytosanitary` y `GET /api/v1/phytosanitary/:id` bajo `authMiddleware`.
  - **Hecho cuando:** Los endpoints están montados en `src/app.ts` y documentados en OpenAPI (`/api/docs`).

- [ ] **T06 — Escribir pruebas de integración para Evaluaciones e Historial Fitosanitario**
  - **Trazabilidad:** `RF-01` a `RF-10`, `HU-15` a `HU-21`.
  - **Descripción:** Crear `tests/integration/phytosanitary.test.ts` verificando alta exitosa (`201`), reintento idempotente por `clientId` (`200`), preservación de múltiples evaluaciones en el mismo lote sin sobrescritura, filtrado por cuartel/riesgo, rechazo `400` por confianza inválida y aislamiento `404` frente a otros agricultores.
  - **Hecho cuando:** `npm test` pasa en verde toda la suite y se actualiza `MEMORY.md`.
