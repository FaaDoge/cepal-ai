# Tareas de Implementación 001-auth-y-zonas — Autenticación, Seguridad y Zonas de Cultivo

- **Especificación:** `specs/001-auth-y-zonas/spec.md`
- **Plan Técnico:** `specs/001-auth-y-zonas/plan.md`
- **Rama de trabajo:** `feat/backend-ep01-auth` (creada desde `backend` según `GIT.md`)

---

## Lista de Tareas (Ordenadas por Dependencia)

- [x] **T01 — Inicializar proyecto base Node.js + TypeScript + Express + Pino + Vitest**
  - **Trazabilidad:** `RNF-02`, Constitución (Principios 1, 4 y 6).
  - **Descripción:** Configurar `package.json`, `tsconfig.json`, Express base (`src/app.ts`, `src/server.ts`), logger Pino con redacción de secretos (`src/config/logger.ts`), validador de entorno (`src/config/env.ts`), manejador global de errores en español (`src/middlewares/error.middleware.ts`) y configuración de Vitest + Supertest.
  - **Hecho cuando:** `npm run build` compila sin errores y un test smoke `GET /api/v1/health` pasa en verde con `npm test`.

- [x] **T02 — Definir esquema Prisma para `User`, `Zone` y `Lot`**
  - **Trazabilidad:** `RF-01`, `RF-10`, `RF-12`, `RF-13`, `RF-16`, `HU-01`, `HU-05`, `HU-07`.
  - **Descripción:** Crear `prisma/schema.prisma` con los modelos `User`, `Zone` y `Lot`, incluyendo claves primarias UUID, relaciones con `userId`, índices únicos compuestos `@@unique([userId, clientId])` y `@@unique([userId, name])`, y cliente Prisma singleton (`src/config/prisma.ts`).
  - **Hecho cuando:** `npx prisma validate` y `npx prisma generate` ejecutan sin errores y los tipos TypeScript quedan generados.

- [x] **T03 — Implementar funciones puras de dominio y esquemas Zod para Autenticación**
  - **Trazabilidad:** `RF-01`, `RF-03`, `RNF-01`, `RNF-02`, `HU-01`, `HU-02`.
  - **Descripción:** Crear `src/domain/auth.rules.ts` (normalización de email, construcción de payload JWT) y `src/schemas/auth.schema.ts` (`registerSchema` con email válido y contraseña >= 8 caracteres, `loginSchema`) con mensajes de validación en español, junto con sus pruebas unitarias en `tests/unit/auth.rules.test.ts`.
  - **Hecho cuando:** `npm test tests/unit/auth.rules.test.ts` pasa al 100% validando normalización y rechazos de formato.

- [x] **T04 — Implementar servicio, controlador, middleware JWT y rutas de Autenticación**
  - **Trazabilidad:** `RF-01` a `RF-08`, `RNF-01`, `HU-01` a `HU-04`.
  - **Descripción:** Implementar `src/services/auth.service.ts` (hash con bcrypt, emisión de JWT de 7-30 días configurable, auto-login al registrar), `src/middlewares/auth.middleware.ts` (verificación Bearer token), `src/controllers/auth.controller.ts` y `src/routes/auth.routes.ts` (`POST /register`, `POST /login`, `POST /logout`).
  - **Hecho cuando:** Los endpoints de autenticación están montados en `src/app.ts` y protegidos con validación Zod.

- [x] **T05 — Escribir pruebas de integración para Autenticación y Protección de Rutas**
  - **Trazabilidad:** `RF-01` a `RF-08`, `HU-01` a `HU-04`.
  - **Descripción:** Crear `tests/integration/auth.test.ts` con Supertest probando registro con auto-login (`201`), conflicto por correo duplicado (`409`), contraseña menor a 8 caracteres (`400`), login válido (`200`), credenciales inválidas (`401`), logout (`200`) y rechazo `401` en rutas protegidas sin token.
  - **Hecho cuando:** Todos los casos de `tests/integration/auth.test.ts` pasan en verde ejecutando `npm test`.

- [x] **T06 — Implementar funciones puras de dominio y esquemas Zod para Zonas y Lotes**
  - **Trazabilidad:** `RF-10`, `RF-11`, `RF-13`, `RF-16`, `HU-05`, `HU-07`.
  - **Descripción:** Crear `src/domain/zone.rules.ts` (normalización de nombres, generación determinística de `"Lote 1"` por defecto cuando no se envían lotes) y `src/schemas/zone.schema.ts` (`createZoneSchema`, `createLotSchema` exigiendo `clientId` UUID y `name` no vacío), junto con `tests/unit/zone.rules.test.ts`.
  - **Hecho cuando:** `npm test tests/unit/zone.rules.test.ts` pasa en verde verificando la creación del lote por defecto y normalización de nombres.

- [x] **T07 — Implementar servicio, controlador y rutas de Zonas y Lotes con idempotencia y aislamiento**
  - **Trazabilidad:** `RF-09` a `RF-16`, `RNF-03`, `RNF-04`, `HU-04` a `HU-07`.
  - **Descripción:** Implementar `src/services/zone.service.ts`, `src/controllers/zone.controller.ts` y `src/routes/zone.routes.ts` para `POST /api/v1/zones`, `GET /api/v1/zones`, `GET /api/v1/zones/:id` y `POST /api/v1/zones/:id/lots`, aplicando filtro estricto por `req.user.id`, retorno idempotente por `clientId` y respuesta `404` cuando el recurso pertenezca a otro agricultor.
  - **Hecho cuando:** Las rutas de zonas y lotes responden según contrato y están documentadas en Swagger (`/api/docs`).

- [x] **T08 — Escribir pruebas de integración para Zonas, Idempotencia y Aislamiento Multi-agricultor**
  - **Trazabilidad:** `RF-09` a `RF-16`, `RNF-03`, `HU-04` a `HU-07`.
  - **Descripción:** Crear `tests/integration/zones.test.ts` verificando alta de cuartel con lote por defecto (`201`), reintento idempotente con el mismo `clientId` (`200` sin duplicar), rechazo por nombre duplicado en el mismo agricultor (`409`), permiso de mismo nombre en agricultores distintos (`201`) y respuesta `404` cuando un agricultor consulta o agrega lotes a una zona ajena.
  - **Hecho cuando:** `npm test` ejecuta toda la suite unitaria y de integración en verde y se actualiza `MEMORY.md`.
