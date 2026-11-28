# MEMORY.md — Estado y Memoria Técnica del Backend

## 1. Estado Actual del Proyecto
- **Fase:** Fase 3 Completada (Cloud DB & Vercel Serverless Ready) — Esquema sincronizado en Prisma Postgres (`db.prisma.io`), adaptación serverless para Vercel (`api/index.ts`, `vercel.json`) lista, `npm run build` (`prisma generate && tsc`) y `npm test` (40/40 tests) en verde.
- **Ramas Git (jerarquía `production` -> `backend` -> `feat/backend-<épica>` según `GIT.md`):**
  - `production` (`8ae73ae`, rama base compartida creada desde `main` / `origin/production`).
  - `backend` (rama base del backend derivada desde `production` y sincronizada con todas las épicas 1 a 5).
  - `feat/backend-ep01-auth-zonas`: Implementación completa de `001-auth-y-zonas` (`T01` a `T08` completadas).
  - `feat/backend-ep03-riegos`: Implementación completa de `002-riegos` (`T01` a `T07` completadas).
  - `feat/backend-ep04-historial-fitosanitario`: Implementación completa de `003-historial-fitosanitario` (`T01` a `T06` completadas).
  - `feat/backend-ep05-sync-offline`: Implementación completa de `004-sync-offline` (`T01` a `T06` completadas).
  - `feat/backend-vercel-deploy`: Adaptación serverless para Vercel, configuración de CORS (`CORS_ORIGIN`), scripts `postinstall`/`build` con `prisma generate` y conexión verificada con Prisma Postgres (`sslmode=require`).

## 2. Decisiones Técnicas Clave Implementadas
- **Stack (Node.js + TS + Express + Prisma + Postgres + Zod + Pino + Swagger + Vitest/Supertest):** Tipado estricto, validación con mensajes en español y Swagger expuesto en `/api/docs` y `/api/docs.json`.
- **Adaptación Serverless para Vercel:** `src/app.ts` exporta la instancia pura de Express sin invocar `app.listen`; `src/server.ts` levanta el puerto local únicamente cuando `process.env.VERCEL !== '1'`; `api/index.ts` y `vercel.json` enrutan todas las peticiones HTTP (`/api/(.*)` y `/(.*)`) a la función serverless.
- **Autenticación Rural Resiliente (`001-auth-y-zonas`):** Registro con auto-login inmediato (`POST /api/v1/auth/register`), login JWT de vigencia prolongada (`14d` por defecto, configurable 7-30d) y aislamiento multi-agricultor que responde `404` ante recursos ajenos.
- **Zonas y Lotes con Lote por Defecto (`001-auth-y-zonas`):** `POST /api/v1/zones` crea automáticamente `"Lote 1"` con UUID determinístico si no se envían lotes explícitos.
- **Máquina de Estados e Inmutabilidad de Riegos (`002-riegos`):** Estados `SCHEDULED` (`Programado`), `ACTIVE` (`Activo`), `PAUSED` (`En pausa`), `COMPLETED` (`Finalizado`). Todo turno `COMPLETED` es inmutable (`409 Conflict` ante intentos de modificación) y exige `waterDepthMm > 0`.
- **Ingesta Fitosanitaria Desacoplada (`003-historial-fitosanitario`):** `POST /api/v1/phytosanitary` almacena resultados del diagnosticador IA (`diseaseName`, `confidencePct` 0..100, `riskLevel` bilingüe `Bajo/Medio/Alto/Crítico`, `verdict`, `evaluatedAt`) de forma append-only e idempotente.
- **Sincronización Offline-First por Lotes (`004-sync-offline`):** `POST /api/v1/sync/check`, `POST /api/v1/sync/batch` (procesamiento jerárquico `zones -> lots -> irrigations -> phytosanitary` con resolución `zoneClientId -> serverId` en memoria y aislamiento `try/catch` por ítem individual) y `GET /api/v1/sync/pull`.

## 3. Aprendizajes y Trampas Resueltas
- **Ejecución In-Process para Supertest:** `tests/setup.ts` despacha peticiones HTTP directamente a la instancia de Express sobre un socket Duplex en memoria, permitiendo correr toda la suite de integración en ~2 segundos.
- **Doble Respaldo de Persistencia (`PrismaClient` + `InMemoryStore` en Test):** `src/config/prisma.ts` opera con `PrismaClient` contra PostgreSQL (`sslmode=require`) en desarrollo/producción y con almacenamiento relacional en memoria durante `vitest` (o contra Postgres real si `TEST_USE_POSTGRES=true`).

## 4. Próximos Pasos Inmediatos
1. Desplegar el proyecto en Vercel configurando `Root Directory` = `services/backend-node` y las variables de entorno de producción.
2. Esperar revisión del responsable antes de fusionar `feat/backend-vercel-deploy` en `backend` y `production`.
