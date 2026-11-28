# MEMORY.md — Diario de Estudio y Proyecto (`apps/mobile/`)
Memoria del proyecto entre sesiones. Máximo ~50 líneas: resume o elimina lo que ya no aporte.

## Estado actual
- Configuración base en `apps/mobile/`: `AGENTS.md`, `design.md`, `docs/constitution.md` y protocolo de Git en `cepal-ai/git.md`.
- **Diseños de Stitch descargados en `apps/mobile/stitch_designs/` (Proyecto `15738493985975130999` — *Cepal Viticulture Health Monitor*):**
  - `design.md`, carpeta `html/` (5 pantallas HTML) y carpeta `screenshots/` (5 capturas `.jpg`: Escáner Foliar, Historial Local, Dictamen y Diagnóstico Fitosanitario, Brixy IA y Control de Riegos).
- **Ciclo documental SDD completo (`spec.md` + `plan.md` + `tasks.md`) en cada carpeta de `apps/mobile/specs/` (0 código de producción escrito aún):**
  1. `spec-001-cabecera-navegacion-modo-oscuro/` (`spec.md`, `plan.md`, `tasks.md` — HU-01: Cabecera, Modo Oscuro/Claro y 4 pestañas).
  2. `spec-002-panel-lateral-referencia-soporte/` (`spec.md`, `plan.md`, `tasks.md` — HU-02: Drawer con catálogo, estado local, liberar caché temporal, guía 3 pasos y API/soporte).
  3. `spec-003-escaner-foliar-camara-validacion/` (`spec.md`, `plan.md`, `tasks.md` — HU-03: Visor foliar, luz óptima, galería, obturador, ajustes flash/zoom y compresión 800x800).
  4. `spec-004-informe-dictamen-flujo-guardado/` (`spec.md`, `plan.md`, `tasks.md` — HU-04: Informe de Dictamen en Historial, severidad, plan de manejo verificable, guardar local o consultar a Brixy).
  5. `spec-005-historial-local-resumen-filtrado/` (`spec.md`, `plan.md`, `tasks.md` — HU-05: Resumen sanitario Sana/Alerta/Crítico, buscador y 5 chips de filtro).
  6. `spec-006-chat-agronomico-brixy-offline/` (`spec.md`, `plan.md`, `tasks.md` — HU-06: Chat con Brixy IA, tarjetas de acción agronómica, sugerencias rápidas y modo offline).
  7. `spec-007-control-turnos-riego-parcelas/` (`spec.md`, `plan.md`, `tasks.md` — HU-07: Panel hídrico general, tarjetas por cuartel/lote y controles Iniciar/Pausar/Configurar/Nuevo Turno).

## Aprendizajes y errores a evitar
- Trabajar **exclusivamente** dentro de `apps/` (`apps/mobile/` y `apps/admin-panel/`). Prohibido tocar `services/`.
- Prohibido usar emojis o `BackdropFilter` (blurs); usar solo iconos vectoriales lineales y superficies opacas de alto contraste.
- Todas las funciones puras de lógica deben recibir `"hoy"` como parámetro explícito (nunca depender de `DateTime.now()` interno).
- Nunca hacer `git push` o `git pull` sin advertir antes rama origen y destino y pedir confirmación explícita.

## Decisiones (y por qué)
- **Funciones puras con `"hoy"` + Contratos verificables con `node --test`:** Permite validar de inmediato los algoritmos de mapas de estado, filtros sanitarios, compresión y cálculo de turnos de riego en CLI antes de acoplar widgets.
- **Tareas granulares (20–30 min) con `"Hecho cuando:"`:** Cada `tasks.md` sigue el orden estricto Dominio -> Datos Mock -> Controlador -> UI -> Tests con trazabilidad `RF-0X.Y`.

## Próximos pasos
- Ejecutar la implementación guiada por `tasks.md` empezando por la Fase 1 (Dominio y contratos `node --test`) o inicializar el esqueleto Flutter en `apps/mobile/` cuando el usuario lo indique.
