# Plan 001 — Preprocesamiento en RAM y Compuertas de Control (Óptica y Botánica)

## 1. Mapeo de Requisitos Funcionales (RF) de `spec001`
- **RF-101**: Recepción de imagen vía `HTTP POST` en formato binario `multipart/form-data` o JSON con `Base64`.
- **RF-102**: Decodificación 100% en memoria RAM (`io.BytesIO` + `Pillow`) a matriz 3D RGB de `NumPy` `(H, W, 3)` sin escritura en disco.
- **RF-103**: Redimensionamiento inteligente con interpolación `LANCZOS` a un máximo de `800px` en su lado mayor conservando relación de aspecto.
- **RF-104**: Compuerta Óptica mediante varianza del operador Laplaciano (`>= 100.0`); rechazo inmediato con `HTTP 400` si `< 100.0`.
- **RF-105**: Compuerta Botánica mediante promedio píxel a píxel de Excess Green $\text{ExG} = 2G - R - B$ (`>= 12.0`); rechazo inmediato con `HTTP 400` si `< 12.0`.

---

## 2. Archivos a Crear o Modificar y su Responsabilidad

| Archivo | Acción | Responsabilidad | RF Cubiertos |
| :--- | :--- | :--- | :--- |
| `src/schemas/preprocessing.py` | Crear | Modelos de entrada (`Base64ImageRequest`), salida de preprocesamiento (`PreprocessedImage`) y error de compuerta (`GateRejectionResponse`). | RF-101, RF-104, RF-105 |
| `src/vision/preprocessing.py` | Crear | Funciones puras para decodificar bytes/Base64 en RAM (`BytesIO`), normalizar a RGB, redimensionar con Lanczos (`<= 800px`) y exportar JPEG en RAM. | RF-101, RF-102, RF-103 |
| `src/vision/gates.py` | Crear | Funciones puras matemáticas para calcular la varianza Laplaciana (Compuerta Óptica) y el índice Excess Green ExG (Compuerta Botánica). | RF-104, RF-105 |
| `tests/test_spec001_gates.py` | Crear | Suite de tests unitarios deterministas con matrices sintéticas (nítida, borrosa, hoja verde, pared gris, 4K) sin red ni disco. | RF-101 a RF-105 |

---

## 3. Funciones Puras de Lógica

1. `decode_image_to_rgb_bytesio(raw_bytes: bytes) -> tuple[np.ndarray, tuple[int, int]]` (**RF-101, RF-102**)
   - Recibe bytes crudos (extraídos de `multipart` o decodificados de `Base64`), los envuelve en `io.BytesIO`, abre con `Image.open()`, convierte a `RGB` y retorna `(rgb_array, (original_width, original_height))`.
2. `resize_lanczos_max_dimension(rgb_array: np.ndarray, max_dim: int = 800) -> tuple[np.ndarray, bytes]` (**RF-103**)
   - Si `max(height, width) > max_dim`, calcula la nueva escala proporcional y aplica `Image.Resampling.LANCZOS`. Exporta también los bytes JPEG en un buffer `io.BytesIO` (`quality=85`) listos para Vertex AI.
3. `compute_laplacian_variance(rgb_array: np.ndarray) -> float` (**RF-104**)
   - Convierte `rgb_array` a escala de grises y calcula `float(cv2.Laplacian(gray, cv2.CV_64F).var())`.
4. `compute_excess_green_mean(rgb_array: np.ndarray) -> float` (**RF-105**)
   - Convierte canales a `float32`: `r, g, b = rgb[:,:,0], rgb[:,:,1], rgb[:,:,2]`. Calcula `exg = (2.0 * g) - r - b` y retorna `float(np.mean(exg))`.
5. `evaluate_control_gates(rgb_array: np.ndarray, min_laplacian: float = 100.0, min_exg: float = 12.0) -> GateEvaluationResult` (**RF-104, RF-105**)
   - Ejecuta en orden la Compuerta Óptica y la Compuerta Botánica; si la primera falla, corta ejecución inmediatamente y retorna el motivo de rechazo.

---

## 4. Algoritmo en Pseudocódigo

```text
FUNCIÓN preprocess_and_validate(payload_entrada, max_dim=800, umbral_laplaciano=100.0, umbral_exg=12.0):
    1. SI payload_entrada es Base64:
           raw_bytes = base64_decode(limpiar_prefijo_data_uri(payload_entrada))
       SINO SI payload_entrada es multipart:
           raw_bytes = leer_stream_en_ram(payload_entrada)
       SINO:
           LANZAR ErrorHTTP(400, "Formato de entrada inválido")

    2. buffer_entrada = BytesIO(raw_bytes)
       pil_img = PIL.Image.open(buffer_entrada).convert("RGB")
       dims_originales = (pil_img.width, pil_img.height)

    3. lado_mayor = MAX(pil_img.width, pil_img.height)
       SI lado_mayor > max_dim:
           escala = max_dim / lado_mayor
           nuevo_tamano = (REDONDEAR(pil_img.width * escala), REDONDEAR(pil_img.height * escala))
           pil_img = pil_img.resize(nuevo_tamano, método=LANCZOS)

    4. matriz_rgb = numpy.asarray(pil_img, dtype=uint8) # Dimensiones: (H, W, 3)

    5. # Compuerta 1: Óptica (Nitidez)
       gris = cv2.cvtColor(matriz_rgb, COLOR_RGB2GRAY)
       varianza_laplaciana = cv2.Laplacian(gris, CV_64F).var()
       SI varianza_laplaciana < umbral_laplaciano:
           RETORNAR RechazoHTTP400(
               gate_failed="optical_gate",
               laplacian_variance=varianza_laplaciana,
               threshold_required=umbral_laplaciano
           )

    6. # Compuerta 2: Botánica (Excess Green)
       R = float32(matriz_rgb[:, :, 0])
       G = float32(matriz_rgb[:, :, 1])
       B = float32(matriz_rgb[:, :, 2])
       exg_promedio = PROMEDIO((2.0 * G) - R - B)
       SI exg_promedio < umbral_exg:
           RETORNAR RechazoHTTP400(
               gate_failed="botanical_gate",
               laplacian_variance=varianza_laplaciana,
               exg_mean=exg_promedio,
               threshold_required=umbral_exg
           )

    7. buffer_jpeg = BytesIO()
       pil_img.save(buffer_jpeg, format="JPEG", quality=85)
       RETORNAR ImagenValidada(
           matriz_rgb=matriz_rgb,
           jpeg_bytes=buffer_jpeg.getvalue(),
           dims_originales=dims_originales,
           dims_procesadas=(pil_img.width, pil_img.height),
           laplacian_variance=varianza_laplaciana,
           exg_mean=exg_promedio
       )
```

---

## 5. Contrato en la Interfaz (HTTP / JSON)
- Si cualquiera de las dos compuertas falla, la capa HTTP serializa `GateRejectionResponse` con estado **`HTTP 400 Bad Request`**, indicando qué compuerta rechazó la foto (`optical_gate` o `botanical_gate`), el mensaje explicativo en español para el viticultor y las métricas obtenidas vs. el umbral requerido (**RF-104, RF-105**).

---

## 6. Decisiones Técnicas Justificadas y Alternativas Descartadas

| Decisión | Justificación | Alternativa Descartada |
| :--- | :--- | :--- |
| **`io.BytesIO` 100% en RAM** | Evita latencia de escritura en el sistema de archivos efímero de Cloud Run y cumple el principio 5 de la Constitución. | Guardar en `/tmp` con `tempfile.NamedTemporaryFile` (descartado por latencia y riesgo de fuga de datos). |
| **Interpolación `LANCZOS` a `<= 800px`** | Preserva bordes de esporas y nervaduras foliares para el Laplaciano mientras reduce >90% los píxeles de una foto 12MP. | `BILINEAR` o `NEAREST` (descartados porque suavizan o distorsionan bordes, alterando la varianza Laplaciana). |
| **Compuerta Óptica + ExG antes de Vertex AI** | Filtra en `< 25 ms` en CPU fotos borrosas o no vegetales, ahorrando el 100% del costo y latencia de Vertex AI en envíos inválidos. | Enviar toda foto directamente a Gemini para que diga si es una hoja (descartado por alto costo y consumo innecesario de cuota). |

---

## 7. Estrategia de Tests (`pytest`)
- **Sin red ni archivos en disco**: Se generan imágenes sintéticas en memoria con NumPy/Pillow:
  1. **Test Lanczos (`RF-102, RF-103`)**: Matriz `4000x3000x3` -> verifica reducción exacta a `800x600x3`.
  2. **Test Compuerta Óptica (`RF-104`)**: Imagen uniforme/desenfocada (varianza `< 100`) -> verifica rechazo `optical_gate`; imagen con bordes de alta frecuencia (`>= 100`) -> verifica aprobación.
  3. **Test Compuerta Botánica (`RF-105`)**: Imagen gris/marrón nítida (`ExG < 12.0`) -> verifica rechazo `botanical_gate`; imagen verde foliar nítida (`ExG >= 12.0`) -> verifica aprobación.
  4. **Test Dual Entrada (`RF-101`)**: Verifica que los mismos bytes por `multipart` y `Base64` produzcan idéntico resultado numérico.
