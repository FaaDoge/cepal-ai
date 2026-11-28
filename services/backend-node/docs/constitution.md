# Constitución del Backend — CEPAL MVP

1. **Alcance y Simplicidad:** Trabajo exclusivo en `services/backend-node/` con el stack acordado (Node/TS/Express/Prisma/Postgres); cero dependencias no justificadas ni sobreingeniería.
2. **La Spec Manda (SDD):** No se implementa nada ausente en la spec activa aprobada (`specs/NNN-*/`); ante dudas, decisiones de diseño o ambigüedades, detenerse y consultar.
3. **Separación de Responsabilidades:** Desacoplar rutas/controladores HTTP de la lógica de negocio y acceso a datos (Prisma); reglas agronómicas y sincronización deben ser puras y testables.
4. **Tests como Puerta de Calidad:** Validación con Zod obligatoria en toda entrada; prohibido avanzar o integrar cambios con tests en rojo (`npm test` con Vitest/Supertest debe estar en verde).
5. **Seguridad e Integridad:** Contraseñas hasheadas (bcrypt), autorización estricta por agricultor propietario, inmutabilidad de registros históricos e idempotencia offline con UUIDs sin pérdida de datos.
6. **Idioma y Trazabilidad Git:** Código, variables y esquemas en inglés; respuestas de API, errores, specs y docs en español; cumplimiento estricto de `GIT.md` y actualización de `MEMORY.md`.
