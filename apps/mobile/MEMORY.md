# MEMORY.md — Diario de Estudio y Proyecto (`apps/mobile/`)
Memoria del proyecto entre sesiones. Máximo ~50 líneas: resume o elimina lo que ya no aporte.

## Estado actual
- Configuración base en `apps/mobile/`: `AGENTS.md`, `design.md`, `docs/constitution.md`, `stitch_designs/` y protocolo de Git en `cepal-ai/git.md`.
- **Implementación completa de las 7 Especificaciones SDD (`spec-001` a `spec-007`) en `apps/mobile/lib/`, `apps/mobile/test/` y contratos `node --test`:**
  1. `spec-001-cabecera-navegacion-modo-oscuro` (HU-01: Cabecera global Cepal, toggle Modo Claro/Oscuro y barra inferior Berry `#631D36` con las 4 pestañas).
  2. `spec-002-panel-lateral-referencia-soporte` (HU-02: Drawer Catálogo Cepal con 4 patologías, diagnóstico offline, liberar caché temporal a 0 MB sin borrar informes, guía de 3 pasos y API/soporte).
  3. `spec-003-escaner-foliar-camara-validacion` (HU-03: Visor foliar con retícula Lime `#D4E990`, píldoras Visor Activo y Luz Óptima, galería 64dp, obturador Berry 96dp, ajustes flash/zoom/lote y compresión 800x800).
  4. `spec-004-informe-dictamen-flujo-guardado` (HU-04: Informe clínico en Historial tras escanear, severidad, agente causal, checklist de Plan de Manejo Agronómico, botón Consultar a Brixy IA y Guardar Dictamen).
  5. `spec-005-historial-local-resumen-filtrado` (HU-05: Resumen sanitario 4 registros con barra segmentada Sana 25% / Alerta 50% / Crítico 25%, buscador pill y 5 chips: Todas, Mildiu, Oídio, Botrytis, Hoja Sana).
  6. `spec-006-chat-agronomico-brixy-offline` (HU-06: Chat con Brixy IA Agro v2.4, burbujas Berry/Surface con 3 tarjetas de acción, chips rápidos Dosis azufre Oídio y Riego en envero y respaldo offline).
  7. `spec-007-control-turnos-riego-parcelas` (HU-07: Panel ejecutivo Berry con anillo de humedad promedio 62%, zonas activas 1 de 3, tarjetas por parcela y controles Iniciar/Pausar, Configurar y Nuevo Turno).
- **Flujo Git por ramas completado:** Cada spec se implementó en su propia rama (`spec-001-*` a `spec-007-*`) y se unió con `git merge --no-ff` a la rama `apps`.

## Aprendizajes y errores a evitar
- Trabajar **exclusivamente** dentro de `apps/` (`apps/mobile/` y `apps/admin-panel/`). Jamás tocar `services/`.
- Prohibido usar emojis o `BackdropFilter`; usar solo vectores lineales (`CepalVectorIcon`) y paleta VidSana (`#902C4E` Berry, `#D4E990` Lime siempre con texto `#2F3B12`).
- Todas las funciones puras reciben `"hoy"` como parámetro explícito.
- Nunca hacer `git push` o `git pull` sin advertir antes rama origen y destino y pedir confirmación explícita.

## Decisiones (y por qué)
- **TDD Contract-First (`node --test` + Widget Tests):** Se escribieron y ejecutaron los tests de contrato primero para cada spec (`25/25` tests en verde) antes de consolidar la capa de UI y fusionar su rama en `apps`.

## Próximos pasos
- Ejecutar o previsualizar la aplicación en emulador/dispositivo (`flutter run`) o trabajar en `apps/admin-panel/` si el usuario lo solicita.
