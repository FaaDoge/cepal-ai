# MEMORY.md — Estado y Memoria Técnica del Backend

## 1. Estado Actual del Proyecto
- **Fase:** Fase 1 Completada — Especificaciones, Planes Técnicos y Tareas (SDD) listos para las 4 unidades del MVP.
- **Gobernanza:** `GIT.md`, `AGENTS.md` y `docs/constitution.md` activos y verificados.
- **Especificaciones SDD Completadas (`Estado: borrador` listas para implementación):**
  1. `specs/001-auth-y-zonas/` (`spec.md`, `plan.md`, `tasks.md` — T01 a T08): Épicas 1 y 2 (PB-01 a PB-03, PB-05 a PB-07, PB-10 / HU-01 a HU-07).
  2. `specs/002-riegos/` (`spec.md`, `plan.md`, `tasks.md` — T01 a T07): Épica 3 (PB-11, PB-13 a PB-16, PB-18, PB-19 / HU-08 a HU-14).
  3. `specs/003-historial-fitosanitario/` (`spec.md`, `plan.md`, `tasks.md` — T01 a T06): Épica 4 (PB-20 a PB-25, PB-28 / HU-15 a HU-21).
  4. `specs/004-sync-offline/` (`spec.md`, `plan.md`, `tasks.md` — T01 a T06): Épica 5 (PB-29 a PB-36 / HU-22 a HU-29).
- **Próximo hito:** Iniciar la implementación guiada por tests comenzando por `001-auth-y-zonas/tasks.md` en su rama correspondiente derivada de `backend`.

## 2. Decisiones Técnicas Clave
- **Stack (Node.js + TS + Express + Prisma + Postgres + Zod + Pino + Vitest/Supertest):** Tipado de extremo a extremo, validaciones con mensajes en español y funciones puras de dominio en `src/domain/*.rules.ts`.
- **Autenticación Rural Resiliente:** Registro con auto-login inmediato (sin bloqueo por OTP/email en campo) y JWT stateless de vigencia prolongada configurable (7 a 30 días, default 14d).
- **Jerarquía Agronómica y Lote por Defecto:** `Zone` (Cuartel) -> `Lot` (Lote). Si el agricultor crea una zona rápida sin desglosar lotes, se crea automáticamente `"Lote 1"` con UUID determinístico para que riegos y evaluaciones siempre tengan un `lotId` válido.
- **Inmutabilidad y Máquina de Estados de Riego:** Estados `SCHEDULED` (`Programado`), `ACTIVE` (`Activo`), `PAUSED` (`En pausa`), `COMPLETED` (`Finalizado`). Todo turno `COMPLETED` y toda evaluación fitosanitaria son estrictamente inmutables (append-only, cero sobrescritura ni borrado).
- **Desacoplamiento del Motor IA:** El backend NO ejecuta inferencia; ingiere y valida resultados del diagnosticador (`diseaseName`, `confidencePct` 0..100, `riskLevel` bilingüe `Bajo/Medio/Alto/Crítico`, `verdict`, `evaluatedAt`).
- **Sincronización Offline-First Tolerante a Fallos:** Índices únicos compuestos `@@unique([userId, clientId])` en todas las entidades sincronizables. El endpoint `/api/v1/sync/batch` procesa jerárquicamente (`zones -> lots -> irrigations -> phytosanitary`), resuelve referencias `zoneClientId -> serverId` en memoria y aísla fallos por ítem individual (`try/catch` por elemento) para garantizar cero pérdida de datos válidos.

## 3. Trampas a Evitar y Aprendizajes
- **Aislamiento Multi-tenant (`404` vs `403`):** Ante intentos de consultar o asociar zonas, lotes, riegos o diagnósticos de otro agricultor, responder siempre `404 No encontrado` para evitar enumeración de recursos ajenos.
- **Validación por Ítem en Batch Sync:** En `/api/v1/sync/batch`, no rechazar el payload completo si un solo ítem tiene un error de dominio; validar cada elemento dentro del bucle del servicio para persistir los válidos y reportar el fallido en `results`.
- **Desfase Temporal en Campo:** Preservar siempre la fecha de captura en el dispositivo (`startedAt`, `completedAt`, `evaluatedAt`) en UTC junto con `timezoneOffset`, separada del `createdAt` de recepción en servidor.

## 4. Próximos Pasos Inmediatos
1. Validar con el usuario la aprobación de las 4 carpetas de especificaciones (`001` a `004`).
2. Crear/cambiar a la rama de trabajo desde `backend` siguiendo `GIT.md`.
3. Ejecutar las tareas de `specs/001-auth-y-zonas/tasks.md` (T01 a T08) verificando cada paso con `npm test`.
