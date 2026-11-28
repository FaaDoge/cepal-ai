# Plan 002 — Segmentación Foliar y Cálculo Matemático de Daño en Python

## 1. Mapeo de Requisitos Funcionales (RF) de `spec002`
- **RF-201**: Separación de la hoja respecto al fondo mediante umbralización de color sobre la matriz RGB `(H, W, 3)` para obtener la máscara foliar total (`mask_leaf`).
- **RF-202**: Detección de zonas cloróticas y necróticas dentro de la hoja (pérdida de clorofila donde el canal Rojo sube y el canal Verde cae) para obtener la máscara de daño (`mask_damaged`).
- **RF-203**: Cálculo matemático exacto del porcentaje de superficie foliar afectada ($\frac{\text{Área Dañada}}{\text{Área Total de Hoja}} \times 100$) y conteo de píxeles analizados.

---

## 2. Archivos a Crear o Modificar y su Responsabilidad

| Archivo | Acción | Responsabilidad | RF Cubiertos |
| :--- | :--- | :--- | :--- |
| `src/schemas/foliar.py` | Crear | Modelo tipado `FoliarAnalysisResult` con conteo de píxeles totales, área de hoja, píxeles sanos, píxeles dañados y porcentaje de daño foliar. | RF-203 |
| `src/vision/segmentation.py` | Crear | Funciones puras con NumPy/OpenCV para segmentar la hoja del fondo, detectar clorosis/necrosis y calcular el porcentaje exacto de superficie foliar afectada. | RF-201, RF-202, RF-203 |
| `tests/test_spec002_segmentation.py` | Crear | Suite de tests deterministas con hojas sintéticas (100% sana, 25% dañada, 50% dañada con fondo no vegetal). | RF-201, RF-202, RF-203 |

---

## 3. Funciones Puras de Lógica

1. `segment_leaf_mask(rgb_array: np.ndarray) -> np.ndarray` (**RF-201**)
   - Recibe la matriz RGB `(H, W, 3)` y combina umbralización cromática (tejido vegetal `ExG > 0` o saturación/tono foliar en HSV que incluye tejido verde, amarillento clorótico y marrón necrótico dentro de la lámina foliar, descartando fondos acromáticos oscuros o blancos saturados). Retorna máscara booleana 2D `mask_leaf` de forma `(H, W)`.
2. `detect_chlorotic_and_necrotic_masks(rgb_array: np.ndarray, mask_leaf: np.ndarray) -> tuple[np.ndarray, np.ndarray]` (**RF-202**)
   - Dentro de `mask_leaf == True`, evalúa la relación de canales `R`, `G`, `B`:
     - **Clorosis** (`mask_chlorotic`): pérdida parcial de clorofila (halos amarillos/aceitosos donde $R \ge 0.9 \cdot G$ y brillo medio-alto, o $2G - R - B < 15$ con $R > B$).
     - **Necrosis** (`mask_necrotic`): tejido muerto/oscuro o marrón rojizo ($R > G$ y baja reflectancia verde).
   - Retorna `(mask_chlorotic, mask_necrotic)`.
3. `calculate_foliar_damage(rgb_array: np.ndarray) -> FoliarAnalysisResult` (**RF-201, RF-202, RF-203**)
   - Orquesta `segment_leaf_mask` y `detect_chlorotic_and_necrotic_masks`, cuenta los píxeles y calcula:
     $$\text{foliar\_damage\_percentage} = \text{round}\left(\frac{\text{damaged\_area\_pixels}}{\text{leaf\_area\_pixels}} \times 100.0, 2\right)$$

---

## 4. Algoritmo en Pseudocódigo

```text
FUNCIÓN calculate_foliar_damage(matriz_rgb):
    1. H, W, _ = dimensiones(matriz_rgb)
       total_image_pixels = H * W
       R = float32(matriz_rgb[:, :, 0])
       G = float32(matriz_rgb[:, :, 1])
       B = float32(matriz_rgb[:, :, 2])

    2. # Paso 1: Separar hoja del fondo (RF-201)
       hsv = cv2.cvtColor(matriz_rgb, COLOR_RGB2HSV)
       S = hsv[:, :, 1]
       V = hsv[:, :, 2]
       exg = (2.0 * G) - R - B
       # Es tejido foliar si tiene verdor positivo O si es tejido pigmentado (clorótico/necrótico) no acromático
       mask_verde_sano = (exg >= 10.0) Y (G > R)
       mask_lesion_foliar = (S >= 35) Y (V >= 25) Y (V <= 245) Y (R >= G * 0.85) Y (R > B)
       mask_leaf = mask_verde_sano O mask_lesion_foliar
       leaf_area_pixels = CONTAR_VERDADEROS(mask_leaf)

    3. # Paso 2: Detectar zonas cloróticas y necróticas dentro de la hoja (RF-202)
       # Donde la clorofila se degrada: el canal Rojo sube respecto al Verde
       mask_chlorotic = mask_leaf Y (NO mask_verde_sano) Y (V >= 90)
       mask_necrotic  = mask_leaf Y (NO mask_verde_sano) Y (V < 90)
       mask_damaged   = mask_chlorotic O mask_necrotic

    4. # Paso 3: Calcular porcentaje exacto de superficie foliar afectada (RF-203)
       damaged_area_pixels = CONTAR_VERDADEROS(mask_damaged)
       healthy_green_pixels = leaf_area_pixels - damaged_area_pixels
       foliar_damage_percentage = REDONDEAR((damaged_area_pixels / MAX(leaf_area_pixels, 1)) * 100.0, 2)
       chlorotic_ratio = REDONDEAR((CONTAR_VERDADEROS(mask_chlorotic) / MAX(leaf_area_pixels, 1)) * 100.0, 2)
       necrotic_ratio  = REDONDEAR((CONTAR_VERDADEROS(mask_necrotic) / MAX(leaf_area_pixels, 1)) * 100.0, 2)

    5. RETORNAR FoliarAnalysisResult(
           total_image_pixels=total_image_pixels,
           leaf_area_pixels=leaf_area_pixels,
           healthy_green_pixels=healthy_green_pixels,
           damaged_area_pixels=damaged_area_pixels,
           foliar_damage_percentage=foliar_damage_percentage,
           chlorotic_ratio=chlorotic_ratio,
           necrotic_ratio=necrotic_ratio
       )
```

---

## 5. Contrato en la Interfaz (Hacia Vertex AI y JSON HTTP 200)
- El objeto `FoliarAnalysisResult` se expone en el bloque `"foliar_analysis"` del JSON final (`HTTP 200`) y sus valores (`foliar_damage_percentage`, `chlorotic_ratio`, `necrotic_ratio`, `leaf_area_pixels`) se inyectan como datos cuantitativos verificados dentro del prompt agronómico de **Gemini 2.5 Flash** (**RF-203**).

---

## 6. Decisiones Técnicas Justificadas y Alternativas Descartadas

| Decisión | Justificación | Alternativa Descartada |
| :--- | :--- | :--- |
| **Operaciones vectorizadas en NumPy/OpenCV** | Calcula máscaras sobre `800x600` (`480,000` píxeles) en `< 10 ms` en CPU estándar de Cloud Run sin GPUs. | Bucles `for` en Python puro píxel a píxel o redes pesadas tipo U-Net/Mask R-CNN (descartados por lentitud en CPU y peso de imagen Docker). |
| **Desglose en clorosis + necrosis (`R` sube, `G` cae)** | Refleja directamente la fisiología de Mildiú (halos amarillos cloróticos), Oídio y Podredumbre (necrosis), dando contexto biológico real a Gemini. | Medir solo píxeles no verdes incluyendo el fondo (descartado porque confundiría el fondo de la foto con daño de la hoja). |

---

## 7. Estrategia de Tests (`pytest`)
- **Tests con matrices controladas**:
  1. **Hoja 100% sana (`RF-201, RF-203`)**: Matriz con hoja verde (`RGB=(40, 180, 40)`) sobre fondo negro/blanco acromático -> `foliar_damage_percentage == 0.0`.
  2. **Hoja con 25% de daño (`RF-202, RF-203`)**: Matriz con `300,000` píxeles de hoja verde y `100,000` píxeles de lesión clorótica/necrótica (`RGB=(190, 160, 40)` y `RGB=(120, 70, 30)`) -> verifica que `leaf_area_pixels == 400000`, `damaged_area_pixels == 100000` y `foliar_damage_percentage == 25.0`.
