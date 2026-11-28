# Tasks 001 — Preprocesamiento en RAM y Compuertas de Control (Óptica y Botánica)

Tareas ordenadas por dependencia (máx. 20–30 min por tarea), verificables con `pytest`.

- [x] **T01 — Definir esquemas de datos de preprocesamiento y rechazo de compuertas**
  - **Cubre**: RF-101, RF-104, RF-105
  - **Archivo**: `src/schemas/preprocessing.py`
  - **Detalle**: Crear las estructuras de datos tipadas (`Base64ImageRequest`, `ControlGateMetrics`, `GateRejectionResponse` y `PreprocessedImageResult`) con mensajes en español.
  - **Hecho cuando**: Se pueden instanciar y serializar a JSON los modelos de éxito y de error (`optical_gate` y `botanical_gate`) sin errores de validación.

- [x] **T02 — Implementar decodificación en RAM (`BytesIO`) para binario y Base64**
  - **Cubre**: RF-101, RF-102
  - **Archivo**: `src/vision/preprocessing.py`
  - **Detalle**: Implementar `extract_image_bytes()` (con soporte para `multipart` y strings `Base64` con o sin cabecera `data:image/...`) y `decode_image_to_rgb_bytesio()` que devuelve el array NumPy 3D `(H, W, 3)` y dimensiones originales sin tocar disco.
  - **Hecho cuando**: Un test en `pytest` envía una imagen en bytes crudos y en Base64 y obtiene exactamente la misma matriz NumPy `(H, W, 3)` en memoria.

- [x] **T03 — Implementar redimensionamiento inteligente con interpolación Lanczos (`<= 800px`)**
  - **Cubre**: RF-102, RF-103
  - **Archivo**: `src/vision/preprocessing.py`
  - **Detalle**: Implementar `resize_lanczos_max_dimension(rgb_array, max_dim=800)` usando `Image.Resampling.LANCZOS` y exportación del buffer JPEG optimizado en `BytesIO`.
  - **Hecho cuando**: Un test en `pytest` comprueba que una imagen `4000x3000` se reduce a `800x600`, una de `640x480` mantiene `640x480`, y los bytes devueltos son un JPEG válido en RAM.

- [x] **T04 — Implementar Compuerta Óptica (Varianza del Laplaciano >= 100.0)**
  - **Cubre**: RF-104
  - **Archivo**: `src/vision/gates.py`
  - **Detalle**: Implementar `compute_laplacian_variance(rgb_array)` usando `cv2.Laplacian(gray, cv2.CV_64F).var()` y validación contra el umbral `100.0`.
  - **Hecho cuando**: Un test en `pytest` verifica que una imagen desenfocada da varianza `< 100.0` (rechazada) y una imagen con textura nítida da `>= 100.0` (aprobada).

- [x] **T05 — Implementar Compuerta Botánica (Índice Excess Green `2G - R - B >= 12.0`)**
  - **Cubre**: RF-105
  - **Archivo**: `src/vision/gates.py`
  - **Detalle**: Implementar `compute_excess_green_mean(rgb_array)` calculando píxel a píxel $2G - R - B$ en `float32` y `evaluate_control_gates()` que encadena Compuerta Óptica -> Compuerta Botánica.
  - **Hecho cuando**: Un test en `pytest` verifica que una imagen nítida gris/pared da `ExG < 12.0` (rechazada por `botanical_gate`) y una imagen nítida con hoja verde da `ExG >= 12.0` (aprobada).

- [x] **T06 — Completar suite de tests unitarios deterministas de `spec001`**
  - **Cubre**: RF-101, RF-102, RF-103, RF-104, RF-105
  - **Archivo**: `tests/test_spec001_gates.py`
  - **Detalle**: Integrar las pruebas de extremo a extremo del módulo `preprocess_and_validate()` verificando tiempos `< 50ms`, ausencia de escrituras en disco y códigos de rechazo `HTTP 400`.
  - **Hecho cuando**: `pytest tests/test_spec001_gates.py` pasa al 100% en verde.
