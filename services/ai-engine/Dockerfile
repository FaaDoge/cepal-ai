# Contenedor Docker con Linux ligero (Debian slim) y Python 3.12 para Google Cloud Run (Spec 004)
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=8080 \
    GCP_PROJECT_ID=minecraft-hardcore-508002 \
    GCP_LOCATION=us-central1 \
    GEMINI_MODEL_ID=gemini-2.5-flash

WORKDIR /app

# Instalar dependencias de Python sin caché para mantener la imagen ultraligera
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY src/ ./src/

# Google Cloud Run inyecta la variable de entorno $PORT (por defecto 8080)
EXPOSE 8080

CMD ["sh", "-c", "uvicorn src.main:app --host 0.0.0.0 --port ${PORT:-8080}"]
