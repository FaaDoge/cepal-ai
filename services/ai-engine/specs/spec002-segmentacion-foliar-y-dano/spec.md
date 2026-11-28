# Spec 002 — Segmentación Foliar y Cálculo Matemático de Daño en Python

## 1. Objetivo
Analizar matemáticamente la matriz RGB de la hoja de vid (previamente validada por las compuertas óptica y botánica) para aislar la superficie foliar del fondo, detectar tejido clorótico y necrótico, y calcular con precisión el porcentaje de superficie foliar afectada antes de ensamblar el prompt para Vertex AI.

## 2. Pipeline Matemático de Segmentación

### 2.1. Separación de la Hoja del Fondo (Máscara Foliar Total)
- **Entrada**: Matriz NumPy RGB `(H, W, 3)` redimensionada (`<= 800px`).
- **Umbralización de Color**:
  - Se genera la máscara binaria de tejido foliar total (`mask_leaf`) combinando umbralización en espacio RGB/ExG y HSV para capturar tanto el tejido foliar verde sano como las zonas lesionadas contenidas dentro del contorno foliar, excluyendo tierra, cielo o fondo.
  - Se calcula `total_leaf_pixels = np.count_nonzero(mask_leaf)`.

### 2.2. Detección de Zonas Cloróticas y Necróticas (Máscara de Daño)
- **Fundamento Biológico y Matemático**:
  - En las zonas afectadas por hongos (manchas de aceite/halos amarillos de Mildiú, micelio/necrosis de Oídio o lesiones marrones de Podredumbre), ocurre degradación de clorofila: **el canal Rojo ($R$) sube y el canal Verde ($G$) cae**.
- **Detección**:
  - Dentro de la región activa de la hoja (`mask_leaf`), se identifican los píxeles donde la relación cromática indica clorosis (amarillamiento: $R \ge G$ con intensidad media-alta) o necrosis (oscurecimiento/marrón: caída de $G$ con predominancia relativa de $R$ sobre $G$ y $B$).
  - Se genera la máscara binaria de daño (`mask_damaged`) restringida a `mask_leaf`.
  - Se calcula `damaged_leaf_pixels = np.count_nonzero(mask_damaged)`.
  - Se calcula `healthy_green_pixels = total_leaf_pixels - damaged_leaf_pixels`.

### 2.3. Cálculo Exacto del Porcentaje de Superficie Foliar Afectada
- **Fórmula**:
  $$\text{Porcentaje de Daño Foliar (\%)} = \left( \frac{\text{Área Dañada}}{\text{Área Total de la Hoja}} \right) \times 100$$
- El valor se redondea a 2 decimales (`float`, rango `0.00` a `100.00`).

## 3. Salida del Módulo de Segmentación
El módulo entrega al orquestador un diccionario/estructura tipada con las métricas listas para inyectarse en el prompt de Vertex AI y en la respuesta final JSON:

```json
{
  "total_image_pixels": 480000,
  "leaf_area_pixels": 312400,
  "healthy_green_pixels": 254606,
  "damaged_area_pixels": 57794,
  "foliar_damage_percentage": 18.5,
  "chlorotic_ratio": 12.3,
  "necrotic_ratio": 6.2
}
```

## 4. Criterios de Aceptación y Tests
- [ ] Hoja sintética 100% verde sana produce `foliar_damage_percentage` cercano a `0.0%` (`< 2.0%`).
- [ ] Hoja sintética con un cuadrante (25%) de píxeles cloróticos/necróticos ($R > G$) sobre la máscara foliar devuelve `foliar_damage_percentage` exacto (`25.0% ± 1.0%`).
- [ ] El fondo no vegetal fuera de la máscara de la hoja no altera el cálculo del porcentaje de daño foliar.
