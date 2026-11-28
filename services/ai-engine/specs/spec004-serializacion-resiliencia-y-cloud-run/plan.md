# Plan 004 — Retorno, Serialización JSON, Reintentos y Despliegue en Cloud Run + Docker

## 1. Mapeo de Requisitos Funcionales (RF) de `spec004`
- **RF-401**: Manejo de errores y límites de cuota de Vertex AI (`HTTP 429` / `503` / `500`) mediante algoritmo de reintento automático con *exponential backoff*.
- **RF-402**: Fusión de las métricas calculadas por Python (tiempos de respuesta, valores de compuertas óptica y botánica, dimensiones y píxeles analizados, % de daño foliar) con el dictamen clínico de Gemini.
- **RF-403**: Serialización y retorno de la respuesta en un JSON final limpio con código `HTTP 200` (o `HTTP 400` en rechazo de compuerta / `HTTP 503` si persiste saturación tras reintentos).
- **RF-404**: Empaquetado en contenedor Docker con Linux ligero (`python:3.12-slim` Debian slim) desplegable en **Google Cloud Run** sobre CPU estándar con apagado automático a cero instancias (*scale-to-zero*).

---

## 2. Archivos a Crear o Modificar y su Responsabilidad

| Archivo | Acción | Responsabilidad | RF Cubiertos |
| :--- | :--- | :--- | :--- |
| `src/schemas/response.py` | Crear | Esquema del JSON final consolidado (`TelemetryMetrics`, `FullDiagnosisResponse`). | RF-402, RF-403 |
| `src/ai/retry.py` | Crear | Función pura/decorador de reintento automático con *exponential backoff* ante límites de cuota (`429`) o saturación (`503`) de Vertex AI. | RF-401 |
| `src/pipeline/orchestrator.py` | Crear | Orquestador puro que mide tiempos, encadena `spec001 -> spec002 -> spec003` (con reintentos) y ensambla el JSON final. | RF-401, RF-402, RF-403 |
| `src/main.py` | Crear | Servidor HTTP FastAPI con endpoints `POST /api/v1/analyze` (`multipart` y `Base64`), `POST /api/v1/chat` y `GET /health`. | RF-403, RF-404 |
| `Dockerfile` | Crear | Imagen Docker ligera basada en `python:3.12-slim` con dependencias nativas mínimas para Pillow/OpenCV-headless y arranque en `$PORT`. | RF-404 |
| `requirements.txt` | Crear | Lista mínima de dependencias verificadas (`fastapi`, `uvicorn`, `pillow`, `numpy`, `opencv-python-headless`, `google-genai`, `pydantic`, `pytest`). | RF-404 |
| `tests/test_spec004_pipeline_and_api.py` | Crear | Tests de reintentos ante fallos `429`/`503`, serialización JSON `HTTP 200`/`400` y contrato de endpoints HTTP. | RF-401 a RF-404 |

---

## 3. Funciones Puras de Lógica

1. `execute_with_retry(fn: Callable, max_attempts: int = 3, base_delay_s: float = 1.0, sleep_fn: Callable = time.sleep)` (**RF-401**)
   - Recibe la función de inferencia y una función `sleep_fn` inyectable (para tests instantáneos sin esperar segundos reales). Si captura error de cuota (`429`) o saturación (`503`), reintenta hasta `max_attempts` con espera $base\_delay\_s \times 2^{intento - 1}$.
2. `assemble_final_diagnosis_json(preprocessed: PreprocessedImageResult, foliar: FoliarAnalysisResult, dictamen: ClinicalDictamen, cv_time_ms: float, vertex_time_ms: float) -> FullDiagnosisResponse` (**RF-402, RF-403**)
   - Función pura que une todas las métricas de Python (dimensiones originales y redimensionadas, píxeles analizados, tiempos en ms, valores de compuertas Laplaciana y ExG, daño foliar %) con el `clinical_dictamen` de Gemini 2.5 Flash.

---

## 4. Algoritmo en Pseudocódigo

```text
FUNCIÓN run_full_analysis_pipeline(payload_imagen, hoy, vertex_client, sleep_fn):
    1. t_inicio_cv = reloj_ms()
       resultado_pre = preprocess_and_validate(payload_imagen)
       SI resultado_pre.fue_rechazado:
           RETORNAR RespuestaHTTP(400, resultado_pre.json_rechazo)

    2. resultado_foliar = calculate_foliar_damage(resultado_pre.matriz_rgb)
       cv_time_ms = reloj_ms() - t_inicio_cv

    3. t_inicio_vertex = reloj_ms()
       intento = 1
       MIENTRAS intento <= 3:
           INTENTAR:
               dictamen = diagnose_leaf_with_vertex(
                   jpeg_bytes=resultado_pre.jpeg_bytes,
                   foliar_metrics=resultado_foliar,
                   gate_metrics=resultado_pre.gate_metrics,
                   hoy=hoy,
                   vertex_client=vertex_client
               )
               ROMPER_BUCLE
           CAPTURAR ErrorCuotaOSaturacion (429, 503) COMO err:
               SI intento == 3:
                   RETORNAR RespuestaHTTP(503, {"status": "error", "reason": "Servicio de IA temporalmente saturado"})
               sleep_fn(1.0 * (2 ^ (intento - 1)))
               intento = intento + 1
       vertex_time_ms = reloj_ms() - t_inicio_vertex

    4. json_final = assemble_final_diagnosis_json(
           preprocessed=resultado_pre,
           foliar=resultado_foliar,
           dictamen=dictamen,
           cv_time_ms=cv_time_ms,
           vertex_time_ms=vertex_time_ms
       )
       RETORNAR RespuestaHTTP(200, json_final)
```

---

## 5. Contrato en la Interfaz (HTTP 200 / 400 / 503)
- **`POST /api/v1/analyze`**:
  - **`HTTP 200 OK`**: Devuelve `FullDiagnosisResponse` con `status="success"`, `context`, `telemetry`, `control_gates`, `foliar_analysis` y `clinical_dictamen`.
  - **`HTTP 400 Bad Request`**: Devuelve `GateRejectionResponse` cuando la Compuerta Óptica (`< 100`) o Botánica (`< 12.0`) detiene el flujo antes de Vertex AI.
  - **`HTTP 503 Service Unavailable`**: Devuelve error controlado si Vertex AI falla tras agotarse los reintentos automáticos.

---

## 6. Decisiones Técnicas Justificadas y Alternativas Descartadas

| Decisión | Justificación | Alternativa Descartada |
| :--- | :--- | :--- |
| **`python:3.12-slim` + `opencv-python-headless`** | Imagen Docker ligera (~180 MB) sin librerías gráficas X11 innecesarias, logrando arranques en frío (*cold starts*) de pocos segundos en Cloud Run CPU. | Imagen `python:3.12` completa o imágenes con CUDA/GPU (descartadas por tamaño >1.5 GB, alto costo y lentitud al escalar desde cero). |
| **Inyección de `sleep_fn` y `hoy` en el orquestador** | Permite probar los 3 reintentos de *exponential backoff* en `< 5 ms` en `pytest` sin pausar los tests reales. | `time.sleep` acoplado directamente (descartado porque haría lentos los tests de resiliencia). |

---

## 7. Estrategia de Tests (`pytest`)
1. **Test de Reintentos Automáticos (`RF-401`)**: Simula que Vertex AI lanza `429` en los intentos 1 y 2 y responde bien en el intento 3 -> verifica que el usuario recibe `HTTP 200` y que `sleep_fn` fue llamada con `1.0s` y `2.0s`.
2. **Test de Agotamiento de Cuota (`RF-401`)**: Simula 3 fallos `503` consecutivos -> verifica respuesta `HTTP 503` limpia.
3. **Test de Contrato JSON (`RF-402, RF-403`)**: Envía hoja válida por `POST /api/v1/analyze` y comprueba la presencia y tipos de todos los bloques del JSON final (`HTTP 200`).
