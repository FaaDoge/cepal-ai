# MEMORY.md — Motor IA Vitícola (services/ai-engine)
Memoria del proyecto entre sesiones. Máximo ~50 líneas: resume o elimina lo que ya no aporte.

## Estado actual
- Las 5 especificaciones SDD (`spec001` a `spec005`) están implementadas y verificadas con **24 tests pasando en verde (`pytest`)**.
- Canal WhatsApp en vivo conectado a Meta WhatsApp Cloud API y a Vertex AI (`gemini-2.5-flash` con `gcp-credentials.json`).

## Decisiones (y por qué)
- Cloud Run + Docker (`python:3.12-slim` + `opencv-python-headless`) en CPU estándar: serverless y escala a cero instancias sin gastar GPUs.
- Procesamiento 100% en RAM (`BytesIO`) y Lanczos a máx. 800px: evita tocar disco, reduce latencia y ahorra tokens en Vertex AI.
- Compuertas matemáticas previas (Laplaciano >= 100 y ExG >= 12.0): rechaza fotos borrosas o no vegetales (`HTTP 400`) antes de llamar a Vertex AI.
- Sin sección de Plazo de Carencia ni LMR: reemplazada por información práctica de **enfermedades más comunes en Tarija** (Mildiú, Oídio/Ceniza, Botrytis, Antracnosis), **nombres comerciales de productos reales en Tarija** (Ridomil Gold MZ, Kumulus DF, Acrobat MZ, Folicur, Cupravit, etc. con dosis para **mochila de 20 litros**) y **tiendas agropecuarias en Tarija donde preguntar** (Mercado Campesino / Av. Panamericana, Agripac, Mainter, Ciagro, Semexa y tiendas en Uriondo / El Valle).
- Mensajes de WhatsApp separados por sección: en WhatsApp cada sección (`1. Dictamen y enfermedad en Tarija`, `2. Productos en Tarija para mochila 20L`, `3. Dónde preguntar y comprar en Tarija`) se envía como un mensaje individual separado y sin asteriscos de Markdown.

## Aprendizajes y errores a evitar
- Usar el `phone_number_id` entrante de `metadata` en el webhook de Meta y deduplicar por `message_id` para evitar reintentos duplicados.
- Nunca subir `gcp-credentials.json`, `.env` ni `.venv/` a Git.

## Próximos pasos
- Desplegar contenedor en Google Cloud Run o subir los avances a la rama personal desde `production`.
