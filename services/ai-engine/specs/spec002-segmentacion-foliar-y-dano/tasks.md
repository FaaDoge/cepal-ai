# Tasks 002 — Segmentación Foliar y Cálculo Matemático de Daño en Python

Tareas ordenadas por dependencia (máx. 20–30 min por tarea), verificables con `pytest`.

- [x] **T01 — Crear modelo de datos `FoliarAnalysisResult`**
  - **Cubre**: RF-203
  - **Archivo**: `src/schemas/foliar.py`
  - **Detalle**: Definir la estructura tipada con `total_image_pixels`, `leaf_area_pixels`, `healthy_green_pixels`, `damaged_area_pixels`, `foliar_damage_percentage`, `chlorotic_ratio` y `necrotic_ratio`.
  - **Hecho cuando**: El modelo valida que los porcentajes estén en `[0.0, 100.0]` y serializa limpiamente a diccionario/JSON.

- [x] **T02 — Implementar umbralización para separar la hoja del fondo (`segment_leaf_mask`)**
  - **Cubre**: RF-201
  - **Archivo**: `src/vision/segmentation.py`
  - **Detalle**: Implementar `segment_leaf_mask(rgb_array)` usando operaciones vectorizadas en NumPy/HSV/ExG para aislar la lámina foliar (sana + lesionada) del fondo no vegetal.
  - **Hecho cuando**: Un test en `pytest` con una hoja central sobre fondo acromático devuelve `leaf_area_pixels` exacto al área de la hoja ignorando el fondo.

- [x] **T03 — Implementar detección de zonas cloróticas y necróticas (`detect_chlorotic_and_necrotic_masks`)**
  - **Cubre**: RF-202
  - **Archivo**: `src/vision/segmentation.py`
  - **Detalle**: Identificar dentro de `mask_leaf` los píxeles con pérdida de clorofila donde el canal Rojo sube y el canal Verde cae, separando máscara clorótica y máscara necrótica.
  - **Hecho cuando**: Un test en `pytest` distingue correctamente píxeles verdes sanos (`G >> R`), píxeles amarillos cloróticos (`R >= G`, brillo alto) y píxeles marrones necróticos (`R > G`, brillo bajo).

- [x] **T04 — Implementar cálculo exacto del porcentaje de superficie foliar afectada (`calculate_foliar_damage`)**
  - **Cubre**: RF-201, RF-202, RF-203
  - **Archivo**: `src/vision/segmentation.py`
  - **Detalle**: Integrar las máscaras foliares y calcular `(damaged_area_pixels / leaf_area_pixels) * 100` redondeado a 2 decimales.
  - **Hecho cuando**: Un test en `pytest` con una hoja sintética que tiene exactamente 25% de área dañada devuelve `foliar_damage_percentage == 25.0`.

- [x] **T05 — Completar suite de tests unitarios de segmentación foliar**
  - **Cubre**: RF-201, RF-202, RF-203
  - **Archivo**: `tests/test_spec002_segmentation.py`
  - **Detalle**: Probar casos borde (hoja 100% sana, hoja con daño mixto clorótico + necrótico, distintos tamaños de fondo) y verificar ejecución `< 15ms`.
  - **Hecho cuando**: `pytest tests/test_spec002_segmentation.py` pasa al 100% en verde.
