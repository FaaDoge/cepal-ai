# Constitución — Motor IA Vitícola (services/ai-engine)

1. **Simplicidad del stack**: Contenedor Docker (`python:3.12-slim` Debian) en Cloud Run (CPU serverless scale-to-zero), visión en RAM (Pillow, NumPy, OpenCV) y SDK oficial de Vertex AI (`Gemini 2.5 Flash`).
2. **Relación entre spec y código**: Ningún código se escribe ni modifica sin su especificación previa en `specs/spec00X-*/spec.md`.
3. **Separación entre lógica e interfaz**: El preprocesamiento (Lanczos <= 800px), compuertas (Laplaciano >= 100, ExG `2G-R-B` >= 12.0), segmentación foliar e inferencia en Vertex AI están desacoplados de HTTP y WhatsApp.
4. **Política de tests**: Toda compuerta óptica/botánica, cálculo de daño foliar, reintentos y contrato JSON (`HTTP 200`/`400`) se verifica con tests deterministas sin gastar cuota real de Vertex AI.
5. **Protección de datos y credenciales**: Las fotos (`multipart` o `Base64`) se procesan 100% en memoria RAM (`BytesIO`) sin tocar disco, y `gcp-credentials.json` jamás se expone ni se sube a Git.
6. **Idioma del código y los textos**: Specs, prompts agronómicos de Tarija, dictámenes clínicos (mochila de 20L, plazos de carencia, LMR) y respuestas de WhatsApp siempre en español.
