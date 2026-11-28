# AGENTS.md — Motor IA Vitícola (services/ai-engine)

Servicio serverless en Python 3.12 (Cloud Run + Docker Debian slim) para diagnóstico fitosanitario de la vid en Tarija y asistencia conversacional vía HTTP y WhatsApp (soporte offline en campo).
Procesa imágenes en RAM (`BytesIO`, Pillow Lanczos <= 800px, NumPy/OpenCV), filtra con compuertas matemáticas (Laplaciano >= 100, ExG `2G-R-B` >= 12.0), calcula el % de daño foliar e invoca **Gemini 2.5 Flash** en Vertex AI (`gcp-credentials.json`) para dictaminar patógeno, severidad, receta para mochila de 20L, plazos de carencia y LMR.

## Comandos
- Tests: `pytest`

## Reglas
- Lee `docs/constitution.md` y la spec activa (`specs/spec00X-*/spec.md`) antes de tocar código.

## Memoria
- Al empezar, lee `MEMORY.md` para conocer el estado del proyecto y las decisiones tomadas.
- Al terminar una tarea, actualízalo: estado actual, decisiones importantes (con su porqué) y errores a evitar.
- Mantenlo breve (máximo ~50 líneas): resume o elimina lo que ya no aporte.
- Si algo se convierte en una regla permanente, propón moverlo a `AGENTS.md` en lugar de dejarlo en la memoria.
- No guardes nunca datos sensibles (claves, tokens, datos personales).

## Límites
- ✅ Siempre: actualizar `MEMORY.md` al terminar cada tarea.
- ✅ Siempre: trabajar únicamente dentro de `services/ai-engine/` en ramas propias creadas desde `production`.
- ⚠️ Preguntar antes: agregar nuevas dependencias externas o modificar umbrales matemáticos de las compuertas.
- ❌ Nunca: subir `gcp-credentials.json` a Git, escribir fotos de usuarios en disco o llamar a Vertex AI si fallan las compuertas previas.
