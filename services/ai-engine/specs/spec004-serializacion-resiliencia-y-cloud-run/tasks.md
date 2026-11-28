# Tasks 004 — Retorno, Serialización JSON, Reintentos y Despliegue en Cloud Run + Docker

Tareas ordenadas por dependencia (máx. 20–30 min por tarea), verificables con `pytest`.

- [x] **T01 — Definir esquema JSON consolidado (`FullDiagnosisResponse` y `TelemetryMetrics`)**
  - **Cubre**: RF-402, RF-403
  - **Archivo**: `src/schemas/response.py`
  - **Detalle**: Crear el modelo final que unifica `context`, `telemetry` (tiempos, dimensiones, píxeles analizados), `control_gates`, `foliar_analysis` y `clinical_dictamen`.
  - **Hecho cuando**: Un test en `pytest` serializa una instancia completa de `FullDiagnosisResponse` y coincide exactamente con el contrato JSON de `spec004`.

- [x] **T02 — Implementar algoritmo de reintento automático con Exponential Backoff**
  - **Cubre**: RF-401
  - **Archivo**: `src/ai/retry.py`
  - **Detalle**: Implementar `execute_with_retry(fn, max_attempts=3, base_delay_s=1.0, sleep_fn=time.sleep)` para capturar errores de cuota (`429`) y saturación (`503`).
  - **Hecho cuando**: Un test en `pytest` comprueba que una función que falla 2 veces con `429` y acierta a la 3ra se recupera automáticamente, y si falla 3 veces lanza `VertexQuotaExhaustedError`.

- [x] **T03 — Implementar orquestador del pipeline (`run_full_analysis_pipeline`)**
  - **Cubre**: RF-401, RF-402, RF-403
  - **Archivo**: `src/pipeline/orchestrator.py`
  - **Detalle**: Conectar `preprocess_and_validate` (`spec001`), `calculate_foliar_damage` (`spec002`) y `diagnose_leaf_with_vertex` (`spec003`) envuelto en `execute_with_retry`, midiendo tiempos de ejecución en milisegundos.
  - **Hecho cuando**: Un test en `pytest` verifica que si falla una compuerta devuelve rechazo `400` en `< 50ms` sin llamar a Vertex AI, y si pasa devuelve `FullDiagnosisResponse` completo.

- [x] **T04 — Crear endpoints HTTP en FastAPI (`POST /api/v1/analyze`, `POST /api/v1/chat`, `GET /health`)**
  - **Cubre**: RF-403, RF-404
  - **Archivo**: `src/main.py`
  - **Detalle**: Exponer el endpoint `/api/v1/analyze` aceptando tanto `multipart/form-data` como JSON `Base64`, `/api/v1/chat` para consultas conversacionales y `/health` para sondas de Cloud Run.
  - **Hecho cuando**: Un test con `TestClient` de FastAPI verifica respuestas `HTTP 200` (hoja válida), `HTTP 400` (foto borrosa o sin hoja) y `HTTP 503` (saturación de nube).

- [x] **T05 — Crear `Dockerfile` (`python:3.12-slim`) y `requirements.txt` para Cloud Run**
  - **Cubre**: RF-404
  - **Archivos**: `Dockerfile`, `requirements.txt`
  - **Detalle**: Configurar contenedor Debian slim con Python 3.12, instalación sin caché de `requirements.txt` y comando de arranque escuchando en `${PORT:-8080}` para Cloud Run serverless CPU.
  - **Hecho cuando**: El `Dockerfile` y `requirements.txt` contienen todas las dependencias del proyecto y respetan las prácticas de contenedor ligero para Cloud Run.

- [x] **T06 — Completar suite de tests de integración del pipeline y API HTTP**
  - **Cubre**: RF-401, RF-402, RF-403, RF-404
  - **Archivo**: `tests/test_spec004_pipeline_and_api.py`
  - **Detalle**: Probar todos los flujos HTTP (`multipart`, `Base64`, rechazos de compuertas, reintentos y conversación).
  - **Hecho cuando**: `pytest tests/test_spec004_pipeline_and_api.py` pasa al 100% en verde.
