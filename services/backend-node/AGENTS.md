# AGENTS.md — Backend Node.js (CEPAL MVP)

## 1. Alcance y Entorno
- **Ámbito estricto:** Exclusivamente `services/backend-node/`. Prohibido alterar directorios externos (`apps/`, `services/ai-engine/`, etc.).
- **Stack:** Node.js, TypeScript, Express.js, PostgreSQL + Prisma, Zod, Pino, Swagger/OpenAPI, Vitest + Supertest.
- **Estructura base:** `src/{config,controllers,middlewares,models,routes,services,utils}` y `tests/`.
- **Comandos:** `npm run dev` | `npm run build` | `npm test` | `npx prisma migrate dev` | `npx prisma generate`.

## 2. Convenciones de Código y Documentación
- **Idioma:** Código e identificadores técnicos en **inglés**; mensajes de error, respuestas HTTP y documentación en **español**.
- **Validación y Logs:** Zod para validar cada DTO de entrada; Pino para logs estructurados (nunca registrar contraseñas ni tokens).
- **Documentación API:** Especificación Swagger / OpenAPI siempre sincronizada con rutas y esquemas DTO.

## 3. Reglas de Dominio Críticas
- **Aislamiento Multi-tenant:** Filtrar rigurosamente cada consulta a BD por el `farmerId`/`userId` autenticado.
- **Inmutabilidad Histórica:** Los registros de turnos de riego ejecutados y diagnósticos fitosanitarios son de solo lectura/inserción.
- **Offline-First & Idempotencia:** Ingesta por lotes con UUID generado por el cliente (`client_uuid`/`sync_id`) para evitar duplicados.
- **Timestamps:** Almacenar siempre en UTC (`ISO 8601`) y registrar el offset/zona horaria local reportada por el cliente.

## 4. Flujo de Trabajo (SDD + Git)
- **Flujo SDD:** Leer `docs/constitution.md` y la spec activa en `specs/NNN-*/` antes de escribir código. Actualizar `MEMORY.md` al culminar cada tarea.
- **Git (estricto `GIT.md`):** Trabajar sobre ramas derivadas de `backend` (`feat/backend-ep0X-*`). Ejecutar `git pull` antes de push. Commits atómicos.

## 5. Límites Operativos
- **Siempre:** Validar con Zod, aislar por propietario, escribir tests (Vitest + Supertest) y loguear con Pino.
- **Pregunta antes:** Modificar el esquema de BD (`schema.prisma`), alterar contratos de endpoints o resolver conflictos de Git.
- **Nunca:** Tocar código fuera de `services/backend-node/`, usar comandos destructivos de Git (`--force`, `reset --hard`), ni exponer credenciales/.env.

## 6. Verificación
- Todo endpoint nuevo debe pasar tests de integración (`npm test`), verificación de esquema OpenAPI y tipado estricto sin `any`.
