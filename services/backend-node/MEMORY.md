# MEMORY.md — Estado y Memoria Técnica del Backend

## 1. Estado Actual del Proyecto
- **Fase:** Fase 2 Completada (Build MVP) — Las 4 especificaciones SDD (`001` a `004`) y las 5 Épicas del MVP están implementadas, compiladas y con 100% de tests unitarios y de integración en verde.
- **Ramas Git (jerarquía `production` -> `backend` -> `feat/backend-<épica>` según `GIT.md`):**
  - `production` (`8ae73ae`, rama base compartida creada desde `main` / `origin/production`).
  - `backend` (rama base del backend derivada desde `production` y sincronizada con todas las épicas 1 a 5).
  - `feat/backend-ep01-auth-zonas`: Implementación completa de `001-auth-y-zonas` (`T01` a `T08` completadas).
  - `feat/backend-ep03-riegos`: Implementación completa de `002-riegos` (`T01` a `T07` completadas).
  - `feat/backend-ep04-historial-fitosanitario`: Implementación completa de `003-historial-fitosanitario` (`T01` a `T06` completadas).
  - `feat/backend-ep05-sync-offline`: Implementación completa de `004-sync-offline` (`T01` a `T06` completadas).
- **Verificación de Calidad:** 10 archivos de test (`5 unitarios` + `5 integración`) pasando al 100% con `npm test` y `npm run build` sin errores.

## 2. Decisiones Técnicas Clave Implementadas
- **Stack (Node.js + TS + Express + Prisma + Postgres + Zod + Pino + Swagger + Vitest/Supertest):** Tipado estricto, validación con mensajes en español y Swagger expuesto en `/api/docs` y `/api/docs.json`.
- **Autenticación Rural Resiliente (`001-auth-y-zonas`):** Registro con auto-login inmediato (`POST /api/v1/auth/register`), login JWT de vigencia prolongada (`14d` por defecto, configurable 7-30d) y aislamiento multi-agricultor que responde `404` ante recursos ajenos.
- **Zonas y Lotes con Lote por Defecto (`001-auth-y-zonas`):** `POST /api/v1/zones` crea automáticamente `"Lote 1"` con UUID determinístico si no se envían lotes explícitos.
- **Máquina de Estados e Inmutabilidad de Riegos (`002-riegos`):** Estados `SCHEDULED` (`Programado`), `ACTIVE` (`Activo`), `PAUSED` (`En pausa`), `COMPLETED` (`Finalizado`). Todo turno `COMPLETED` es inmutable (`409 Conflict` ante intentos de modificación) y exige `waterDepthMm > 0`.
- **Ingesta Fitosanitaria Desacoplada (`003-historial-fitosanitario`):** `POST /api/v1/phytosanitary` almacena resultados del diagnosticador IA (`diseaseName`, `confidencePct` 0..100, `riskLevel` bilingüe `Bajo/Medio/Alto/Crítico`, `verdict`, `evaluatedAt`) de forma append-only e idempotente.
- **Sincronización Offline-First por Lotes (`004-sync-offline`):** `POST /api/v1/sync/check`, `POST /api/v1/sync/batch` (procesamiento jerárquico `zones -> lots -> irrigations -> phytosanitary` con resolución `zoneClientId -> serverId` en memoria y aislamiento `try/catch` por ítem individual) y `GET /api/v1/sync/pull`.

## 3. Aprendizajes y Trampas Resueltas
- **Ejecución In-Process para Supertest en Entornos Restringidos:** Se implementó `tests/setup.ts` despachando peticiones HTTP directamente a la instancia de Express sobre un socket Duplex en memoria, permitiendo correr toda la suite de integración en ~2 segundos sin bloqueos de puertos loopback.
- **Doble Respaldo de Persistencia (`PrismaClient` + `InMemoryStore` en Test):** `src/config/prisma.ts` opera con `PrismaClient` contra PostgreSQL en desarrollo/producción y con almacenamiento relacional en memoria durante `vitest`, permitiendo ejecutar `npm test` sin requerir un contenedor Postgres activo.

## 4. Próximos Pasos Inmediatos
1. Para conectar con PostgreSQL local en desarrollo: configurar `DATABASE_URL` en `.env` y ejecutar `npx prisma migrate dev --name init_cepal_mvp`.
2. Levantar el servidor en desarrollo con `npm run dev` (puerto `3001` por defecto) y consultar Swagger en `http://localhost:3001/api/docs`.
3. Esperar revisión del responsable antes de integrar la rama `backend` hacia ramas compartidas del equipo.
