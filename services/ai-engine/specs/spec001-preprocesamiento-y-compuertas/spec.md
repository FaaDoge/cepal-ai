# Spec 001 — Preprocesamiento en RAM y Compuertas de Control (Óptica y Botánica)

## 1. Objetivo
Recibir la imagen capturada por el viticultor vía HTTP POST, procesarla íntegramente en memoria RAM sin tocar el disco, optimizar su resolución mediante interpolación Lanczos y validar su calidad óptica y naturaleza botánica antes de realizar cualquier llamada a Vertex AI.

## 2. Entradas Soportadas (HTTP POST)
El servidor en Python debe aceptar la imagen en dos formatos de entrada:
1. **`multipart/form-data`**: Archivo binario enviado en el campo `image` / `file`.
2. **JSON con `Base64`**: Cadena codificada en Base64 (con o sin prefijo `data:image/...;base64,`).

## 3. Preprocesamiento en Memoria RAM (Zero-Disk I/O)
1. **Lectura en RAM**: Los bytes entrantes se cargan en un buffer `io.BytesIO` en memoria RAM (prohibido guardar archivos temporales en disco).
2. **Decodificación y Matriz RGB**:
   - Se abre la imagen con `Pillow (PIL.Image)` y se normaliza al modo `RGB`.
   - Se convierte a una matriz tridimensional de `NumPy` con forma `(alto, ancho, 3)` (`dtype=uint8`).
3. **Redimensionamiento Inteligente (Lanczos)**:
   - Si el lado mayor de la imagen (`max(alto, ancho)`) supera los **800 píxeles** (ej. fotos 4K o 12 MP de cámara móvil), se reduce manteniendo la relación de aspecto hasta un máximo de **800 píxeles** usando el algoritmo de interpolación **`Image.Resampling.LANCZOS`**.
   - Si la imagen ya es `<= 800px`, conserva sus dimensiones originales.
   - Se re-exporta en memoria a `image/jpeg` optimizado para su posterior envío binario a Vertex AI si supera las compuertas.

## 4. Compuertas de Control Matemáticas (Filtrado Previo a la IA)

### 4.1. Compuerta Óptica (Detección de Desenfoque / Nitidez)
- **Algoritmo**: Conversión de la matriz RGB redimensionada a escala de grises y aplicación del operador **Laplaciano** (`cv2.Laplacian(gray, cv2.CV_64F).var()` o equivalente en NumPy).
- **Umbral**: `varianza_laplaciana >= 100.0`
- **Comportamiento si `< 100.0`**:
  - La imagen se clasifica como borrosa o fuera de foco.
  - Se detiene la ejecución inmediatamente (sin invocar segmentación ni Vertex AI).
  - Se responde con código **`HTTP 400 Bad Request`**:
    ```json
    {
      "status": "rejected",
      "gate_failed": "optical_gate",
      "reason": "La imagen está borrosa o fuera de foco. Por favor tome una foto más nítida de la hoja de vid.",
      "metrics": {
        "laplacian_variance": 64.2,
        "threshold_required": 100.0
      }
    }
    ```

### 4.2. Compuerta Botánica (Índice Excess Green — ExG)
- **Algoritmo**: Cálculo matemático píxel por píxel sobre los canales en coma flotante (`R`, `G`, `B`):
  $$\text{ExG} = 2G - R - B$$
  Se calcula el promedio global de verdor vegetal sobre la imagen.
- **Umbral**: `promedio_exg >= 12.0`
- **Comportamiento si `< 12.0`**:
  - El sistema determina que la foto corresponde a un objeto no vegetal (piso, pared, mano, persona, etc.).
  - Se detiene la ejecución inmediatamente antes de llamar a Vertex AI.
  - Se responde con código **`HTTP 400 Bad Request`**:
    ```json
    {
      "status": "rejected",
      "gate_failed": "botanical_gate",
      "reason": "No se detectó suficiente tejido vegetal (hoja de vid) en la imagen.",
      "metrics": {
        "laplacian_variance": 245.8,
        "exg_mean": 4.7,
        "threshold_required": 12.0
      }
    }
    ```

## 5. Criterios de Aceptación y Tests
- [ ] Carga de imagen vía `multipart/form-data` y `Base64` sin crear archivos en disco.
- [ ] Imagen de `4000x3000` se reduce con Lanczos exactamente a `800x600`.
- [ ] Imagen desenfocada con varianza Laplaciana `< 100.0` devuelve `HTTP 400` (`optical_gate`) y 0 llamadas a Vertex AI.
- [ ] Imagen nítida de una pared o piso con `ExG < 12.0` devuelve `HTTP 400` (`botanical_gate`) y 0 llamadas a Vertex AI.
