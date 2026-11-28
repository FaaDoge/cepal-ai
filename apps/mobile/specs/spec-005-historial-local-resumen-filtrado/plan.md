# PLAN-005: Plan Técnico de Implementación — Listado de Historial Local, Resumen Sanitario y Filtrado (HU-05)

- **Especificación Base:** `apps/mobile/specs/spec-005-historial-local-resumen-filtrado/spec.md`
- **Constitución Aplicada:** `apps/mobile/docs/constitution.md` (Artículos I al VI)
- **Alcance:** Exclusivamente Frontend (`apps/mobile/`). Cero código de producción escrito en esta fase.

---

## 0. Matriz de Requisitos Funcionales (RF) de `SPEC-005`

| Código RF | Descripción del Requisito Funcional (derivado de HU-05 / SPEC-005) | Criterio de Aceptación |
| :--- | :--- | :--- |
| **RF-05.1** | Tarjeta resumen de estado sanitario con **contador total de registros guardados** en el dispositivo y **barra segmentada de distribución porcentual** (`Sana`, `Alerta`, `Crítico`). | `CA-01` |
| **RF-05.2** | Campo de **búsqueda local instantánea** por cuartel, lote o patógeno (nombre común o científico) sin requerir conexión a internet. | `CA-02`, `CA-05` |
| **RF-05.3** | Fila de **filtros rápidos horizontales** con **exactamente 5 opciones**: `Todas`, `Mildiu`, `Oídio`, `Botrytis` y `Hoja Sana`, combinable con la búsqueda por texto. | `CA-02`, `CA-05` |
| **RF-05.4** | Listado virtualizado de **tarjetas de registros guardados**: vista previa comprimida (`cacheWidth/cacheHeight`), cuartel y lote, fecha/hora relativa a `hoy`, diagnóstico, porcentaje de confianza, etiqueta de riesgo y botón **Ver Dictamen**. | `CA-03` |
| **RF-05.5** | Navegación directa desde el botón **Ver Dictamen** de cualquier tarjeta hacia la vista completa del **Informe de Dictamen (`HU-04`)** preservando los filtros al regresar. | `CA-04` |

---

## 1. Archivos a Crear o Modificar y su Responsabilidad

| Ruta del Archivo | Acción | Capa (Art. III) | Responsabilidad Única | RF Cubiertos |
| :--- | :--- | :--- | :--- | :--- |
| `apps/mobile/lib/domain/history/sanitary_distribution.dart` | Crear | Dominio | Entidades inmutables `SanitaryDistribution` (conteos y porcentajes exactos de `Sana`, `Alerta`, `Crítico`) y enum `HistoryFilterCategory` (`todas`, `mildiu`, `oidio`, `botrytis`, `hoja_sana`). | `RF-05.1`, `RF-05.3` |
| `apps/mobile/lib/domain/history/saved_dictamen_summary.dart` | Crear | Dominio | Entidad inmutable `SavedDictamenSummary` con los campos de vista previa para tarjetas del listado. | `RF-05.4` |
| `apps/mobile/lib/domain/history/history_pure_logic.dart` | Crear | Dominio | Funciones puras de cálculo de distribución porcentual, filtrado combinado por categoría + búsqueda textual y ordenamiento cronológico con `"hoy"` como parámetro. | `RF-05.1`, `RF-05.2`, `RF-05.3`, `RF-05.4` |
| `apps/mobile/lib/controllers/history/history_list_controller.dart` | Crear | Controlador | Gestiona `HistoryListState`, conecta con `LocalDictamenRepository` (`HU-04`), mantiene `searchQuery` y `activeCategoryFilter` y abre `Ver Dictamen`. | `RF-05.1` a `RF-05.5` |
| `apps/mobile/lib/ui/history/sanitary_summary_card_widget.dart` | Crear | Presentación | Pinta el contador total de registros guardados y la barra horizontal segmentada (`Sana`, `Alerta`, `Crítico`) sin librerías externas de charts. | `RF-05.1` |
| `apps/mobile/lib/ui/history/history_search_and_filters_bar.dart` | Crear | Presentación | Pinta el `TextField` de búsqueda por cuartel/lote/patógeno y la fila horizontal con los 5 chips (`Todas`, `Mildiu`, `Oídio`, `Botrytis`, `Hoja Sana`). | `RF-05.2`, `RF-05.3` |
| `apps/mobile/lib/ui/history/saved_dictamen_list_card.dart` | Crear | Presentación | Tarjeta `const`/optimizada con miniatura (`cacheWidth: 128, cacheHeight: 128`), lote, fecha, diagnóstico, confianza, badge de riesgo y botón `Ver Dictamen`. | `RF-05.4`, `RF-05.5` |
| `apps/mobile/lib/ui/history/history_screen.dart` | Crear | Presentación | Pantalla principal de la pestaña `Historial` que alterna limpiamente entre el listado (`HU-05`) y el detalle del Dictamen (`HU-04`). | `RF-05.1` a `RF-05.5` |
| `apps/mobile/specs/spec-005-historial-local-resumen-filtrado/contracts/history_logic_contract.mjs` | Crear | Verificación Contract-First | Módulo puro de cálculo sanitario y filtrado local ejecutable con `node --test`. | `RF-05.1` a `RF-05.5` |
| `apps/mobile/test/ui/history/history_screen_test.dart` | Crear | Testing | Pruebas unitarias y de widgets en Flutter verificando `CA-01` a `CA-05`. | `RF-05.1` a `RF-05.5` |

---

## 2. Funciones Puras de Lógica de Dominio (con `"hoy"` como parámetro)

1. **`computeSanitaryDistribution(savedRecords, hoy)`** — *(Cubre `RF-05.1`)*
   - **Entrada:** `savedRecords` (lista de dictámenes guardados localmente), `hoy` (timestamp ISO actual).
   - **Salida:** `{ totalSavedRecords: int, sanaCount: int, sanaPercent: double, alertaCount: int, alertaPercent: double, criticoCount: int, criticoPercent: double, computedAtIso: hoy }`.
   - **Regla:** Si `totalSavedRecords == 0`, devuelve todos los porcentajes en `0.0` (evita división por cero). Cuando `totalSavedRecords > 0`, calcula los porcentajes redondeados a 1 decimal asegurando que los segmentos de la barra representen fielmente la proporción de `sana`, `alerta` y `critico`.

2. **`filterAndSortHistoryRecords(savedRecords, categoryFilter, searchQuery, hoy)`** — *(Cubre `RF-05.2`, `RF-05.3`, `RF-05.4`)*
   - **Entrada:** `savedRecords`, `categoryFilter` (`'todas' | 'mildiu' | 'oidio' | 'botrytis' | 'hoja_sana'`), `searchQuery` (`String`), `hoy`.
   - **Salida:** Lista inmutable de registros filtrados y ordenados del más reciente al más antiguo respecto a `hoy`, enriquecidos con `relativeTimeLabel` (ej. `"Hoy · 10:30"`, `"Ayer"`, `"Hace 3 días"`).
   - **Regla:** Normaliza acentos y mayúsculas/minúsculas (`"oídio"` coincide con `"oidio"`, `"lote 04"` coincide con `"Lote 04"`). Busca simultáneamente en `blockName`, `lotName`, `diagnosisLabel` y `pathogenScientificName`.

3. **`buildCategoryChipsMap(activeCategoryFilter, savedRecords, hoy)`** — *(Cubre `RF-05.3`)*
   - **Entrada:** `activeCategoryFilter`, `savedRecords`, `hoy`.
   - **Salida:** Lista/Mapa de los 5 filtros obligatorios en el orden exacto:
     1. `{ key: 'todas', label: 'Todas', isSelected, count }`
     2. `{ key: 'mildiu', label: 'Mildiu', isSelected, count }`
     3. `{ key: 'oidio', label: 'Oídio', isSelected, count }`
     4. `{ key: 'botrytis', label: 'Botrytis', isSelected, count }`
     5. `{ key: 'hoja_sana', label: 'Hoja Sana', isSelected, count }`

---

## 3. Algoritmo del Mapa en Pseudocódigo

Construye el **Mapa de Historial Sanitario y Registros Filtrados (`HistoryOverviewStateMap`)** *(Cubre `RF-05.1`, `RF-05.2`, `RF-05.3`, `RF-05.4`, `RF-05.5`)*:

```text
ALGORITMO ConstruirMapaHistorialLocal(savedRecords, activeCategoryFilter, rawSearchQuery, selectedDictamenId, hoy)
  ENTRADA:
    savedRecords: Lista de registros guardados en el dispositivo
    activeCategoryFilter: "todas" | "mildiu" | "oidio" | "botrytis" | "hoja_sana"
    rawSearchQuery: Texto ingresado por el viticultor en el buscador
    selectedDictamenId: String opcional (si el usuario pulsó "Ver Dictamen" o vino de HU-03)
    hoy: Timestamp ISO-8601 del instante actual

  SALIDA:
    mapaHistorial: Mapa estructurado con resumen sanitario, barra segmentada, chips, tarjetas e índice por ID

  INICIO
    // 1. Calcular Tarjeta Resumen de Estado Sanitario sobre el total guardado [RF-05.1]
    total <- Longitud(savedRecords)
    conteoSana <- 0; conteoAlerta <- 0; conteoCritico <- 0
    mapaRegistrosPorId <- MAPA_VACIO()

    PARA CADA reg EN savedRecords HACER
      mapaRegistrosPorId[reg.dictamenId] <- reg
      SEGUN reg.riskLevel HACER
        "sana":    conteoSana <- conteoSana + 1
        "alerta":  conteoAlerta <- conteoAlerta + 1
        "critico": conteoCritico <- conteoCritico + 1
      FIN SEGUN
    FIN PARA

    SI total > 0 ENTONCES
      pctSana <- Redondear((conteoSana * 100.0) / total, 1)
      pctAlerta <- Redondear((conteoAlerta * 100.0) / total, 1)
      pctCritico <- Redondear(100.0 - pctSana - pctAlerta, 1)
    SINO
      pctSana <- 0.0; pctAlerta <- 0.0; pctCritico <- 0.0
    FIN SI

    // 2. Construir Fila de 5 Filtros Horizontales Exactos [RF-05.3]
    ordenFiltros <- [
      { "key": "todas",     "label": "Todas" },
      { "key": "mildiu",    "label": "Mildiu" },
      { "key": "oidio",     "label": "Oídio" },
      { "key": "botrytis",  "label": "Botrytis" },
      { "key": "hoja_sana", "label": "Hoja Sana" }
    ]
    chipsFiltro <- LISTA_VACIA()
    PARA CADA f EN ordenFiltros HACER
      AGREGAR A chipsFiltro CREAR_MAPA(
        "key": f.key,
        "label": f.label,
        "isSelected": (f.key == activeCategoryFilter),
        "minTouchDp": 48
      )
    FIN PARA

    // 3. Filtrar por Categoría + Búsqueda por Cuartel, Lote o Patógeno [RF-05.2, RF-05.3]
    queryNormalizada <- NormalizarSinAcentos(Minusculas(RecortarEspacios(rawSearchQuery)))
    tarjetasFiltradas <- LISTA_VACIA()

    PARA CADA reg EN OrdenarPorFechaDescendente(savedRecords) HACER
      cumpleCategoria <- (activeCategoryFilter == "todas") O (reg.categoryKey == activeCategoryFilter)

      textoBuscable <- NormalizarSinAcentos(Minusculas(
        reg.blockName + " " + reg.lotName + " " + reg.diagnosisLabel + " " + reg.pathogenScientificName
      ))
      cumpleBusqueda <- (queryNormalizada == "") O ContieneSubcadena(textoBuscable, queryNormalizada)

      SI cumpleCategoria Y cumpleBusqueda ENTONCES
        etiquetaFecha <- FormatearFechaRelativa(reg.analyzedAtIso, hoy)
        AGREGAR A tarjetasFiltradas CREAR_MAPA(
          "dictamenId": reg.dictamenId,
          "thumbnailPath": reg.thumbnailPath,
          "thumbnailCachePx": 128,
          "blockAndLotLabel": reg.blockName + " · " + reg.lotName,
          "dateTimeLabel": etiquetaFecha,
          "diagnosisLabel": reg.diagnosisLabel,
          "confidenceLabel": reg.confidencePercent + "% confianza",
          "riskLevel": reg.riskLevel,
          "actionButtonLabel": "Ver Dictamen"
        )
      FIN SI
    FIN PARA

    // 4. Resolver si se muestra el listado (HU-05) o el detalle del Dictamen (HU-04) [RF-05.5]
    mostrandoDetalle <- (selectedDictamenId != NULO Y ExisteClave(mapaRegistrosPorId, selectedDictamenId))

    RETORNAR CREAR_MAPA(
      "evaluatedAtIso": hoy,
      "activeMode": mostrandoDetalle ? "DICTAMEN_DETAIL_VIEW" : "HISTORY_LIST_VIEW",
      "selectedDictamen": mostrandoDetalle ? mapaRegistrosPorId[selectedDictamenId] : NULO,
      "summaryCard": {
        "totalSavedRecords": total,
        "totalLabel": total + " registros guardados en el dispositivo",
        "segments": {
          "sana":    { "count": conteoSana,    "percent": pctSana,    "colorHex": "#1E7A4C", "label": "Sana" },
          "alerta":  { "count": conteoAlerta,  "percent": pctAlerta,  "colorHex": "#9A5B00", "label": "Alerta" },
          "critico": { "count": conteoCritico, "percent": pctCritico, "colorHex": "#B42318", "label": "Crítico" }
        }
      },
      "searchAndFilters": {
        "searchQuery": rawSearchQuery,
        "activeCategoryFilter": activeCategoryFilter,
        "filterChips": chipsFiltro
      },
      "filteredCards": tarjetasFiltradas,
      "recordsById": mapaRegistrosPorId
    )
  FIN
```

---

## 4. Cómo se Pinta en la Interfaz (Renderizado Flutter UI)

1. **Tarjeta Resumen de Estado Sanitario (`SanitarySummaryCardWidget`) — *(Cubre `RF-05.1`)*:**
   - Contenedor superior (`padding: 16 dp`, borde sólido `1px`, radio `16 dp`).
   - Encabezado con el número total grande (`28 sp`, `FontWeight.w700`, `tabular-nums`) + etiqueta `"Registros guardados en el dispositivo"`.
   - **Barra Segmentada Porcentual:** `ClipRRect(borderRadius: BorderRadius.circular(999))` de `14 dp` de altura que contiene un `Row` con 3 `Flexible` cuyos `flex` son proporcionales a `sanaCount`, `alertaCount` y `criticoCount`, separados por `2 dp` de color de superficie.
   - Debajo de la barra, una leyenda horizontal de 3 columnas con punto semafórico + etiqueta + porcentaje (`Sana 50%`, `Alerta 33%`, `Crítico 17%`).
2. **Barra de Búsqueda y Filtros Rápidos (`HistorySearchAndFiltersBar`) — *(Cubre `RF-05.2`, `RF-05.3`)*:**
   - `TextField` (`height: 48 dp`, `fontSize: 16 sp`) con icono vectorial de lupa a la izquierda, `hintText: 'Buscar por cuartel, lote o patógeno...'` y botón vectorial `X` para limpiar.
   - Debajo (`SizedBox(height: 12)`), una fila horizontal desplazable (`SingleChildScrollView(scrollDirection: Axis.horizontal)`) con los 5 chips táctiles (`minHeight: 44 dp`): **`Todas`**, **`Mildiu`**, **`Oídio`**, **`Botrytis`**, **`Hoja Sana`**.
3. **Listado Virtualizado de Tarjetas (`SavedDictamenListCard` en `ListView.builder`) — *(Cubre `RF-05.4`, `RF-05.5`)*:**
   - `ListView.builder` para renderizar solo las tarjetas visibles en pantalla.
   - Cada tarjeta incluye:
     - Izquierda: Miniatura `64x64 dp` de la hoja con `cacheWidth: 128, cacheHeight: 128` (Artículo IV.2).
     - Centro: `Cuartel Norte · Lote 04` (`FontWeight.w700`), fecha/hora (`Hoy · 10:30`), diagnóstico (`Mildiu de la Vid`) y porcentaje de confianza (`94% confianza`).
     - Derecha / Inferior: Etiqueta semafórica de riesgo (`Sana`, `Alerta`, `Crítico`) y botón táctil **`Ver Dictamen`** con icono vectorial que invoca `controller.openDictamen(dictamenId)` mostrando `HU-04`.

---

## 5. Decisiones Técnicas Justificadas (y Alternativa Descartada)

| # | Decisión Técnica Elegida | Justificación (Constitución y Campo) | Alternativa Descartada y Por Qué | RF Cubiertos |
| :--- | :--- | :--- | :--- | :--- |
| **DT-05.1** | **Barra segmentada construida con `Row` + `Flexible` nativos en lugar de librería de gráficos (`fl_chart`, `syncfusion`)** | Consume cero dependencias adicionales en `pubspec.yaml` (Art. VI.2) y se pinta en menos de `0.5 ms` en teléfonos antiguos sin canvas pesados. | **Alternativa descartada:** Instalar un paquete externo de gráficos circulares/donuts animados. Descartada por peso innecesario y menor legibilidad bajo el sol que una barra horizontal segmentada. | `RF-05.1` |
| **DT-05.2** | **Filtrado en memoria normalizando diacríticos (`Oídio` == `oidio`) sin debounce bloqueante** | Para colecciones locales de campo (decenas o cientos de registros), el filtrado en Dart toma `< 1 ms`, dando respuesta instantánea sin red (Art. V.1). | **Alternativa descartada:** Búsqueda sensible a tildes/mayúsculas o dependiente de un endpoint remoto `/api/history/search`. Descartada porque en el campo sin red fallaría y escribir tildes en el teclado móvil es lento. | `RF-05.2`, `RF-05.3` |
| **DT-05.3** | **Decodificación restringida `cacheWidth: 128, cacheHeight: 128` en miniaturas del listado** | Reduce el consumo de RAM de cada miniatura a `~64 KB` en el buffer de textura de Flutter, evitando cierres por memoria al hacer scroll rápido (Art. IV.2). | **Alternativa descartada:** Renderizar `Image.file` con la resolución completa dentro del `ListView`. Descartada por provocar *jank* y `OutOfMemoryError` en dispositivos antiguos. | `RF-05.4` |

---

## 6. Estrategia de Tests (`node --test` + `flutter test`)

### 6.1. Validación de Contratos y Lógica Pura con `node --test`
- **Archivo ejecutable:** `apps/mobile/specs/spec-005-historial-local-resumen-filtrado/contracts/history_logic.test.mjs`
- **Comando:** `node --test "e:\cepal ai sdd\cepal-ai\apps\mobile\specs\spec-005-historial-local-resumen-filtrado\contracts\history_logic.test.mjs"`
- **Casos de prueba cubiertos:**
  1. **[Test `RF-05.1`]** `computeSanitaryDistribution` con `hoy = "2026-11-28T12:00:00-04:00"` calcula correctamente `totalSavedRecords` y la distribución porcentual (`Sana`, `Alerta`, `Crítico`) que suma `100%`, manejando también el caso de lista vacía (`0%`).
  2. **[Test `RF-05.2`, `RF-05.3`]** `filterAndSortHistoryRecords` filtra por cualquiera de los 5 chips (`Todas`, `Mildiu`, `Oídio`, `Botrytis`, `Hoja Sana`) y por texto insensible a acentos (`"oidio"`, `"Lote 04"`, `"Cuartel Norte"`).
  3. **[Test `RF-05.4`, `RF-05.5`]** `ConstruirMapaHistorialLocal` asegura que cada tarjeta incluya `thumbnailCachePx: 128`, lote, fecha relativa a `hoy`, diagnóstico, porcentaje de confianza, etiqueta de riesgo y `actionButtonLabel: "Ver Dictamen"`, cambiando a `DICTAMEN_DETAIL_VIEW` cuando se selecciona un `dictamenId`.

### 6.2. Pruebas de Widgets en Flutter (`flutter test`)
- **Archivo:** `apps/mobile/test/ui/history/history_screen_test.dart`
- Verifica la tarjeta resumen, la interacción con los 5 chips de filtro, la búsqueda por lote y la apertura del informe de Dictamen al pulsar `Ver Dictamen`.
