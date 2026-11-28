# SPEC-005: Listado de Historial Local, Resumen Sanitario y Filtrado (HU-05)

- **ID de Historia de Usuario:** `HU-05`
- **Módulo:** `apps/mobile` (`ui/history/`, `domain/history/`, `controllers/history_list_controller.dart`)
- **Alcance Jurisdiccional:** Exclusivamente Frontend (`apps/mobile/`). Cumple con `apps/AGENTS.md` y `apps/mobile/docs/constitution.md`.

---

## 1. Objetivo y Contexto de Campo

> **Historia de Usuario (HU-05):**
> **Como** viticultor, **quiero** visualizar un resumen general de mis registros guardados, buscar por cuartel, lote o patógeno y filtrar por enfermedad, **para** monitorear la sanidad de mis parrales y abrir cualquier dictamen previo.

### Contexto Operativo (Viticultura / Terreno)
Durante el recorrido por varios cuarteles y lotes del viñedo sin conexión a internet, el viticultor acumula decenas de dictámenes foliares en su teléfono. Necesita un tablero sanitario rápido que le muestre qué porcentaje de sus muestras están en estado *Sana*, *Alerta* o *Crítico*, poder filtrar con un solo toque por enfermedad (*Mildiu*, *Oídio*, *Botrytis*, *Hoja Sana*) o buscar un lote específico, y reabrir cualquier dictamen (`HU-04`) de forma instantánea.

---

## 2. Requisitos Funcionales y de Interfaz (UI/UX)

### 2.1. Tarjeta Resumen de Estado Sanitario (`SanitarySummaryCard`)
- **Contador Total de Registros Guardados:**
  - Número destacado de alto contraste (ej. `24 Registros guardados en el dispositivo`) e icono vectorial de almacenamiento local seguro.
- **Barra Segmentada de Distribución Porcentual:**
  - Barra horizontal ligera (`CustomPainter` o `Row` de contenedores proporcionales con constructores `const`, cero librerías de gráficos pesadas) dividida en tres segmentos semafóricos con sus leyendas y porcentajes:
    1. **Sana (Verde):** Ej. `50% (12)`
    2. **Alerta (Ámbar):** Ej. `33% (8)`
    3. **Crítico (Rojo):** Ej. `17% (4)`

### 2.2. Búsqueda y Filtros Rápidos
- **Campo de Búsqueda Local Instantánea:**
  - `TextField` de alto contraste con icono vectorial de lupa y botón para limpiar texto (`clear`).
  - Filtra en memoria (< 16ms, sin llamadas de red) por coincidencias parciales en:
    - Nombre o código de **Cuartel** (ej. `"Cuartel Norte"`, `"C-02"`).
    - Nombre o código de **Lote** (ej. `"Lote 04"`).
    - Nombre común o científico del **Patógeno** (ej. `"Mildiu"`, `"Plasmopara"`, `"Oídio"`).
- **Fila de Filtros Horizontales (*Category Filter Chips*):**
  - Lista horizontal desplazable (`SingleChildScrollView` / `ListView.separated` horizontal, altura `48 dp`) con **exactamente** estas 5 categorías:
    1. `Todas`
    2. `Mildiu`
    3. `Oídio`
    4. `Botrytis`
    5. `Hoja Sana`

### 2.3. Tarjetas de Registros Guardados (`SavedDictamenCard`)
Lista vertical virtualizada (`ListView.builder` obligatorio para rendimiento en celulares antiguos) donde cada tarjeta presenta:
1. **Vista Previa de la Hoja:** Miniatura cuadrada (`64x64 dp`, bordes redondeados simples `8 dp`) renderizada con `cacheWidth: 128, cacheHeight: 128` para no saturar la memoria RAM.
2. **Identificación de Cuartel y Lote:** Texto primario en negrita (ej. `Cuartel Norte · Lote 04`).
3. **Fecha y Hora:** Marca temporal legible (ej. `28 Nov 2026 · 10:30`).
4. **Diagnóstico y Porcentaje de Confianza:** Nombre de la patología o estado saludable junto al porcentaje (ej. `Mildiu de la Vid · 94% confianza`).
5. **Etiqueta de Riesgo:** Badge semafórico (`Sana`, `Alerta`, `Crítico`) con icono vectorial.
6. **Botón *Ver Dictamen*:** Botón táctil (`minHeight: 44-48 dp`) con icono vectorial de flecha/detalle que abre el informe completo en la vista de Dictamen (`HU-04`).

---

## 3. Máquina de Estados de UI (`HistoryListState`)

| Estado | Descripción | Comportamiento Visual |
| :--- | :--- | :--- |
| `HistoryLoading` | Carga inicial de los registros locales del dispositivo. | Indicador lineal discreto. |
| `HistoryLoaded` | Estado normal con lista de registros, tarjeta resumen y filtros activos. | Muestra la tarjeta resumen con la barra segmentada (`Sana`, `Alerta`, `Crítico`), el buscador, los 5 chips (`Todas`, `Mildiu`, `Oídio`, `Botrytis`, `Hoja Sana`) y las tarjetas paginadas/virtualizadas. |
| `HistoryFilteredEmpty` | El filtro o búsqueda por texto no arroja coincidencias. | Mantiene la tarjeta resumen superior y muestra un estado vacío claro con botón `"Limpiar búsqueda y filtros"`. |
| `HistoryCompletelyEmpty` | Aún no hay dictámenes guardados en el dispositivo. | Muestra ilustración vectorial ligera y botón `"Ir al Escáner Foliar"` (cambia al índice `0` de `HU-01`). |
| `HistoryViewingDictamenDetail` | El usuario pulsó `Ver Dictamen` en una tarjeta (o llegó redirigido desde `HU-03`). | Renderiza el `DictamenReportView` (`HU-04`); al pulsar retroceso vuelve instantáneamente a `HistoryLoaded` conservando el filtro y posición de scroll. |

---

## 4. Contratos de Datos y Modelos de Dominio (DTO / JSON Schema)

### 4.1. Resumen Sanitario y Estado de Listado (`SanitaryHistoryOverviewDto`)
```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "SanitaryHistoryOverviewDto",
  "type": "object",
  "required": [
    "totalSavedRecords",
    "distribution",
    "activeCategoryFilter",
    "searchQuery",
    "records"
  ],
  "properties": {
    "totalSavedRecords": { "type": "integer", "minimum": 0, "example": 12 },
    "distribution": {
      "type": "object",
      "required": ["sanaCount", "sanaPercent", "alertaCount", "alertaPercent", "criticoCount", "criticoPercent"],
      "properties": {
        "sanaCount": { "type": "integer", "example": 6 },
        "sanaPercent": { "type": "number", "example": 50.0 },
        "alertaCount": { "type": "integer", "example": 4 },
        "alertaPercent": { "type": "number", "example": 33.3 },
        "criticoCount": { "type": "integer", "example": 2 },
        "criticoPercent": { "type": "number", "example": 16.7 }
      }
    },
    "activeCategoryFilter": {
      "type": "string",
      "enum": ["todas", "mildiu", "oidio", "botrytis", "hoja_sana"],
      "default": "todas"
    },
    "searchQuery": { "type": "string", "example": "Lote 04" },
    "records": {
      "type": "array",
      "items": {
        "type": "object",
        "required": [
          "dictamenId",
          "thumbnailPath",
          "blockName",
          "lotName",
          "analyzedAtIso",
          "diagnosisLabel",
          "categoryKey",
          "confidencePercent",
          "riskLevel"
        ],
        "properties": {
          "dictamenId": { "type": "string", "example": "DIC-2026-0042" },
          "thumbnailPath": { "type": "string", "example": "assets/mocks/thumb_mildiu.jpg" },
          "blockName": { "type": "string", "example": "Cuartel Norte" },
          "lotName": { "type": "string", "example": "Lote 04" },
          "analyzedAtIso": { "type": "string", "format": "date-time" },
          "diagnosisLabel": { "type": "string", "example": "Mildiu de la Vid" },
          "categoryKey": { "type": "string", "enum": ["mildiu", "oidio", "botrytis", "hoja_sana"] },
          "confidencePercent": { "type": "integer", "minimum": 0, "maximum": 100, "example": 94 },
          "riskLevel": { "type": "string", "enum": ["sana", "alerta", "critico"] }
        }
      }
    }
  }
}
```

---

## 5. Arquitectura y Separación de Capas (Clean UI)

1. **`domain/history/`:**
   - Entidades: `SanitaryDistribution`, `HistoryFilterCategory` (`todas`, `mildiu`, `oidio`, `botrytis`, `hojaSana`), `SavedDictamenSummary`.
   - Caso de uso / Lógica pura: `FilterAndComputeSanitarySummaryUseCase` (calcula porcentajes exactos que suman 100% y aplica filtro combinado de categoría + búsqueda por texto en cuartel/lote/patógeno).
2. **`data/history/`:**
   - Conectado reactivamente con `MockLocalDictamenRepository` (`HU-04`), precargado con muestras realistas de *Mildiu*, *Oídio*, *Botrytis* y *Hoja Sana* en distintos cuarteles y lotes para que el resumen sanitario y filtros sean verificables desde el primer arranque.
3. **`controllers/history/`:**
   - `HistoryListController`: Administra `searchQuery`, `selectedCategory`, la lista filtrada, el resumen porcentual y la selección de un registro para abrir `Ver Dictamen` (`HU-04`).
4. **`ui/history/`:**
   - `HistoryScreen`:
     - `SanitarySummaryCardWidget`
     - `HistorySearchAndFiltersBar`
     - `SavedDictamenListCard` (con `RepaintBoundary` y `cacheWidth`/`cacheHeight`).

---

## 6. Reglas de Rendimiento y Ergonomía en Campo (Constitución Art. IV y V)

- **Virtualización y Memoria de Imágenes (Art. IV.2):**
  - Uso estricto de `ListView.builder` con `itemExtent` o altura predecible para que el scroll en teléfonos antiguos sea a 60 FPS constantes.
  - Todas las vistas previas de hojas en las tarjetas **deben** especificar `cacheWidth: 128` y `cacheHeight: 128` (o usar ilustraciones vectoriales/thumbnails precomprimidos de < 15 KB).
- **Liberación de Controladores:** El `TextEditingController` del buscador debe liberarse en `dispose()`.

---

## 7. Criterios de Aceptación y Pruebas (Verification & Testing)

- [ ] **CA-01 (Tarjeta Resumen Sanitario):** Muestra el contador total de registros guardados en el dispositivo y la barra segmentada con distribución porcentual entre `Sana`, `Alerta` y `Crítico`.
- [ ] **CA-02 (Búsqueda y 5 Filtros Exactos):** Permite buscar por texto (cuartel, lote o patógeno) y filtrar con la fila horizontal de chips: `Todas`, `Mildiu`, `Oídio`, `Botrytis`, `Hoja Sana`.
- [ ] **CA-03 (Tarjetas de Registro Completas):** Cada tarjeta muestra vista previa de la hoja, cuartel y lote, fecha/hora, diagnóstico, porcentaje de confianza, etiqueta de riesgo y el botón `Ver Dictamen`.
- [ ] **CA-04 (Apertura de Dictamen):** Al pulsar `Ver Dictamen`, se abre la vista completa del informe (`HU-04`) correspondiente a ese registro.
- [ ] **CA-05 (Unit & Widget Tests):** Pruebas en `test/domain/history/sanitary_filter_test.dart` y `test/ui/history/history_screen_test.dart` verificando el cálculo porcentual (`Sana/Alerta/Crítico`) y el filtrado combinado por chip + búsqueda de lote.
