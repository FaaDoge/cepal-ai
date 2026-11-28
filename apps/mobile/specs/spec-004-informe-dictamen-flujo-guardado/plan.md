# PLAN-004: Plan Técnico de Implementación — Informe de Dictamen Integrado al Flujo de Historial y Guardado (HU-04)

- **Especificación Base:** `apps/mobile/specs/spec-004-informe-dictamen-flujo-guardado/spec.md`
- **Constitución Aplicada:** `apps/mobile/docs/constitution.md` (Artículos I al VI)
- **Alcance:** Exclusivamente Frontend (`apps/mobile/`). Cero código de producción escrito en esta fase.

---

## 0. Matriz de Requisitos Funcionales (RF) de `SPEC-004`

| Código RF | Descripción del Requisito Funcional (derivado de HU-04 / SPEC-004) | Criterio de Aceptación |
| :--- | :--- | :--- |
| **RF-04.1** | Integración con el flujo de **Historial**: tras escanear o subir una foto en `HU-03`, abrir directamente la sección de **Historial** mostrando la vista del **Informe de Dictamen** con botón de retroceso hacia el listado general (`HU-05`). | `CA-01`, `CA-02` |
| **RF-04.2** | Cabecera visual con la **fotografía de la hoja analizada** acompañada de las etiquetas de **nivel de riesgo** (`Sana`, `Alerta`, `Crítico`), **porcentaje de confianza**, **cuartel/lote** y **fecha/hora** formateada respecto a `hoy`. | `CA-02` |
| **RF-04.3** | Sección de **Resultados clínicos**: nombre común y nombre científico del patógeno, indicadores métricos de **Confianza IA** y **Severidad**, y tarjetas de **Agente Causal** y **Síntomas Observados**. | `CA-03` |
| **RF-04.4** | Lista verificable interactiva (checklist) de **Plan de Manejo Agronómico** con cálculo de progreso de pasos completados por el viticultor. | `CA-03`, `CA-05` |
| **RF-04.5** | Acciones de cierre: botón primario **Consultar a Brixy IA** (trasladando el contexto clínico del dictamen hacia `HU-06`) y botón **Guardar Dictamen** en el almacenamiento local del dispositivo. | `CA-04`, `CA-05` |

---

## 1. Archivos a Crear o Modificar y su Responsabilidad

| Ruta del Archivo | Acción | Capa (Art. III) | Responsabilidad Única | RF Cubiertos |
| :--- | :--- | :--- | :--- | :--- |
| `apps/mobile/lib/domain/dictamen/foliar_dictamen_report.dart` | Crear | Dominio | Entidades inmutables `FoliarDictamenReport`, `AgronomicPlanStep`, `RiskLevel` (`sana`, `alerta`, `critico`) y `BrixyConsultationContext`. | `RF-04.2`, `RF-04.3`, `RF-04.4`, `RF-04.5` |
| `apps/mobile/lib/domain/dictamen/dictamen_pure_logic.dart` | Crear | Dominio | Funciones puras para alternar pasos del checklist agronómico, sellar el guardado local con `"hoy"`, formatear etiquetas temporales relativas a `"hoy"` y construir el payload de contexto para Brixy IA. | `RF-04.1` a `RF-04.5` |
| `apps/mobile/lib/domain/dictamen/local_dictamen_repository.dart` | Crear | Dominio | Interfaz abstracta `LocalDictamenRepository` (`saveDictamenLocally()`, `updateChecklistStep()`, `getDictamenById()`). | `RF-04.4`, `RF-04.5` |
| `apps/mobile/lib/data/dictamen/mock_local_dictamen_repository.dart` | Crear | Datos | Implementación `MockLocalDictamenRepository` en memoria/almacenamiento local que sincroniza los informes guardados con `HU-05` (Historial) y `HU-02` (Contador del Drawer). | `RF-04.4`, `RF-04.5` |
| `apps/mobile/lib/controllers/dictamen/dictamen_report_controller.dart` | Crear | Controlador | Orquesta `DictamenReportState` (`DictamenDraftPreview`, `DictamenChecklistUpdated`, `DictamenSavingLocal`, `DictamenSavedLocal`, `NavigatingToBrixyContext`). | `RF-04.1`, `RF-04.4`, `RF-04.5` |
| `apps/mobile/lib/ui/dictamen/dictamen_header_image_card.dart` | Crear | Presentación | Pinta la barra superior con botón de retroceso y la tarjeta de la foto de la hoja con badges de riesgo, porcentaje de confianza, lote y fecha/hora. | `RF-04.1`, `RF-04.2` |
| `apps/mobile/lib/ui/dictamen/clinical_results_section.dart` | Crear | Presentación | Pinta el nombre común y científico del patógeno y los medidores lineales de *Confianza IA* y *Severidad*. | `RF-04.3` |
| `apps/mobile/lib/ui/dictamen/causal_agent_and_symptoms_cards.dart` | Crear | Presentación | Pinta las tarjetas diferenciadas de *Agente Causal* y lista de *Síntomas Observados* con iconos vectoriales. | `RF-04.3` |
| `apps/mobile/lib/ui/dictamen/verifiable_management_plan_list.dart` | Crear | Presentación | Pinta la lista interactiva de casillas de verificación del *Plan de Manejo Agronómico* (`minHeight: 48 dp` por ítem). | `RF-04.4` |
| `apps/mobile/lib/ui/dictamen/dictamen_action_footer.dart` | Crear | Presentación | Barra inferior con el botón primario `Consultar a Brixy IA` y el botón de acción `Guardar Dictamen`. | `RF-04.5` |
| `apps/mobile/lib/ui/dictamen/dictamen_report_view.dart` | Crear | Presentación | Vista completa del Dictamen integrada en la pestaña Historial. | `RF-04.1` a `RF-04.5` |
| `apps/mobile/specs/spec-004-informe-dictamen-flujo-guardado/contracts/dictamen_logic_contract.mjs` | Crear | Verificación Contract-First | Módulo puro de lógica del dictamen, checklist y empaquetado hacia Brixy ejecutable con `node --test`. | `RF-04.1` a `RF-04.5` |
| `apps/mobile/test/ui/dictamen/dictamen_report_view_test.dart` | Crear | Testing | Pruebas unitarias y de widgets en Flutter verificando `CA-01` a `CA-05`. | `RF-04.1` a `RF-04.5` |

---

## 2. Funciones Puras de Lógica de Dominio (con `"hoy"` como parámetro)

1. **`toggleManagementPlanStep(reportDto, stepId, hoy)`** — *(Cubre `RF-04.4`)*
   - **Entrada:** `reportDto` (`FoliarDictamenReportDto`), `stepId` (`String`), `hoy` (timestamp ISO actual).
   - **Salida:** Nuevo `FoliarDictamenReportDto` inmutable con el paso `stepId` invertido (`isCompleted: !isCompleted`), `completedStepsCount`, `totalStepsCount` y `lastModifiedAtIso: hoy`.
   - **Regla:** No muta la lista original; si `stepId` no existe, devuelve el informe sin cambios.

2. **`markDictamenAsSavedLocally(reportDto, hoy)`** — *(Cubre `RF-04.5`)*
   - **Entrada:** `reportDto`, `hoy`.
   - **Salida:** Nuevo `FoliarDictamenReportDto` con `isSavedLocally: true`, `savedAtIso: hoy` y `saveStatusBadgeLabel: "Guardado en dispositivo"`.
   - **Regla:** Sella el momento exacto de persistencia local usando el parámetro `hoy`.

3. **`buildBrixyContextFromDictamen(reportDto, hoy)`** — *(Cubre `RF-04.5`)*
   - **Entrada:** `reportDto`, `hoy`.
   - **Salida:** Objeto `BrixyConsultationContextDto` que contiene `{ dictamenId, pathogenCommonName, pathogenScientificName, riskLevel, confidencePercent, severityLevel, blockAndLotLabel, pendingPlanSteps, injectedAtIso: hoy, initialPromptText }`.
   - **Regla:** Genera automáticamente una consulta agronómica contextualizada lista para abrirse en `HU-06` (ej. *"Analicé una hoja en Cuartel Norte · Lote 04 con diagnóstico de Mildiu de la Vid (Plasmopara viticola, 94% confianza, severidad alta). ¿Qué tratamiento y protocolo recomiendas?"*).

4. **`formatDictamenTimestampForField(analyzedAtIso, hoy)`** — *(Cubre `RF-04.2`)*
   - **Entrada:** `analyzedAtIso`, `hoy`.
   - **Salida:** `{ formattedDateLabel: String, isFromToday: bool }`.
   - **Regla:** Si la fecha de `analyzedAtIso` coincide con el día de `hoy`, devuelve `"Hoy · HH:mm (DD Mes YYYY)"` para lectura inmediata en el parral.

---

## 3. Algoritmo del Mapa en Pseudocódigo

Construye el **Mapa Clínico del Informe de Dictamen (`DictamenReportViewModelMap`)** *(Cubre `RF-04.1`, `RF-04.2`, `RF-04.3`, `RF-04.4`, `RF-04.5`)*:

```text
ALGORITMO ConstruirMapaInformeDictamen(reportDto, hoy)
  ENTRADA:
    reportDto: FoliarDictamenReportDto
    hoy: Timestamp ISO-8601 del instante actual

  SALIDA:
    mapaDictamen: Mapa inmutable con cabecera, imagen, métricas clínicas, checklist y acciones

  INICIO
    // 1. Resolver semáforo de Nivel de Riesgo de alto contraste [RF-04.2]
    SEGUN reportDto.riskLevel HACER
      "sana":
        semaforo <- { "label": "Sana",    "bg": "#E8F5EE", "fg": "#16603B", "iconKey": "leaf_check_vector" }
      "alerta":
        semaforo <- { "label": "Alerta",  "bg": "#FEF4E2", "fg": "#7A4800", "iconKey": "triangle_alert_vector" }
      "critico":
        semaforo <- { "label": "Crítico", "bg": "#FDECEA", "fg": "#912018", "iconKey": "octagon_critical_vector" }
    FIN SEGUN

    // 2. Formatear ubicación y fecha respecto a "hoy" [RF-04.1, RF-04.2]
    infoFecha <- FormatearFechaCampo(reportDto.analyzedAtIso, hoy)
    etiquetaUbicacion <- reportDto.blockName + " · " + reportDto.lotName

    // 3. Construir Mapa de Resultados Clínicos (Confianza IA y Severidad) [RF-04.3]
    mapaClinico <- CREAR_MAPA(
      "commonName": reportDto.pathogenCommonName,
      "scientificName": reportDto.pathogenScientificName,
      "confidenceMetric": {
        "valuePercent": reportDto.confidencePercent,
        "label": reportDto.confidencePercent + "% Confianza IA",
        "normalizedRatio": reportDto.confidencePercent / 100.0
      },
      "severityMetric": {
        "levelLabel": Capitalizar(reportDto.severityLevel),
        "affectedAreaPercent": reportDto.AffectedFoliarAreaPercent,
        "summaryLabel": "Severidad " + Capitalizar(reportDto.severityLevel) + " (" + reportDto.AffectedFoliarAreaPercent + "% área foliar)"
      },
      "causalAgentCard": {
        "title": "Agente Causal",
        "iconKey": "microscope_agent_vector",
        "description": reportDto.causalAgentDescription
      },
      "observedSymptomsCard": {
        "title": "Síntomas Observados",
        "iconKey": "leaf_symptoms_vector",
        "items": reportDto.observedSymptoms
      }
    )

    // 4. Indexar Lista Verificable de Plan de Manejo Agronómico [RF-04.4]
    pasosCompletados <- 0
    mapaChecklist <- MAPA_VACIO()
    ordenPasos <- LISTA_VACIA()

    PARA CADA paso EN reportDto.agronomicManagementPlan HACER
      SI paso.isCompleted ENTONCES
        pasosCompletados <- pasosCompletados + 1
      FIN SI
      AGREGAR paso.stepId A ordenPasos
      mapaChecklist[paso.stepId] <- CREAR_MAPA(
        "stepId": paso.stepId,
        "instruction": paso.instruction,
        "isCompleted": paso.isCompleted,
        "minTouchDp": 48
      )
    FIN PARA

    totalPasos <- Longitud(ordenPasos)

    // 5. Preparar Acciones de Cierre y Contexto para Brixy IA [RF-04.5]
    contextoBrixy <- ConstruirContextoBrixy(reportDto, hoy)
    mapaAcciones <- CREAR_MAPA(
      "primaryBrixyButton": {
        "label": "Consultar a Brixy IA",
        "iconKey": "brixy_spark_vector",
        "targetTabIndex": 2, // Pestaña "Agente IA"
        "contextPayload": contextoBrixy
      },
      "saveLocalButton": {
        "label": reportDto.isSavedLocally ? "Dictamen Guardado en Dispositivo" : "Guardar Dictamen",
        "iconKey": reportDto.isSavedLocally ? "bookmark_check_vector" : "save_local_vector",
        "isAlreadySaved": reportDto.isSavedLocally
      }
    )

    RETORNAR CREAR_MAPA(
      "evaluatedAtIso": hoy,
      "dictamenId": reportDto.dictamenId,
      "navigationHeader": {
        "backButtonLabel": "Volver al listado de Historial",
        "backTargetSubView": "HISTORY_LIST",
        "persistenceBadge": reportDto.isSavedLocally ? "Guardado localmente" : "Vista previa · Sin guardar"
      },
      "imageHeaderCard": {
        "imagePath": reportDto.imagePath,
        "cacheWidthPx": 480,
        "riskSemaphore": semaforo,
        "confidenceBadge": reportDto.confidencePercent + "% Confianza",
        "locationBadge": etiquetaUbicacion,
        "dateTimeBadge": infoFecha.formattedDateLabel
      },
      "clinicalResults": mapaClinico,
      "managementPlan": {
        "title": "Plan de Manejo Agronómico",
        "progressLabel": pasosCompletados + "/" + totalPasos + " verificados",
        "orderedStepIds": ordenPasos,
        "stepsById": mapaChecklist
      },
      "footerActions": mapaAcciones
    )
  FIN
```

---

## 4. Cómo se Pinta en la Interfaz (Renderizado Flutter UI)

1. **Cabecera y Tarjeta de Fotografía Analizada (`DictamenHeaderImageCard`) — *(Cubre `RF-04.1`, `RF-04.2`)*:**
   - Barra superior de navegación interna de la pestaña Historial con botón izquierdo de retroceso (`48x48 dp`) que invoca `onBackToHistoryList()` y píldora derecha indicando `"Vista previa · Sin guardar"` o `"Guardado localmente"`.
   - Recuadro de la imagen de la hoja (`height: 220 dp`, `borderRadius: 16 dp`, `Image.asset` o `Image.file` con **`cacheWidth: 480`** para proteger la memoria en celulares antiguos).
   - Superpuestas en las esquinas de la tarjeta sobre contenedores sólidos opacos (sin blur):
     - Arriba izquierda: Píldora semafórica de **Nivel de Riesgo** (`Crítico` / `Alerta` / `Sana`) + **Porcentaje de Confianza** (`94% Confianza`).
     - Abajo: Barra sólida con icono vectorial de ubicación (`Cuartel Norte · Lote 04`) y fecha/hora (`Hoy · 11:45`).
2. **Resultados Clínicos (`ClinicalResultsSection` + `CausalAgentAndSymptomsCards`) — *(Cubre `RF-04.3`)*:**
   - Título grande (`22 sp`, `FontWeight.w700`) con el **Nombre común del patógeno** (`Mildiu de la Vid`) y subtítulo con el **Nombre científico** (`Plasmopara viticola`).
   - Fila de 2 tarjetas métricas lado a lado (`Row` con 2 `Expanded`):
     - Tarjeta 1: **Confianza IA** (`94%`) con barra lineal de progreso.
     - Tarjeta 2: **Severidad** (`Alta · 35% área foliar`) con indicador semafórico.
   - Tarjeta de **Agente Causal** y tarjeta de **Síntomas Observados** con viñetas vectoriales lineales.
3. **Checklist de Plan de Manejo Agronómico (`VerifiableManagementPlanList`) — *(Cubre `RF-04.4`)*:**
   - Encabezado con contador `"Plan de Manejo Agronómico (1/3 verificados)"`.
   - Lista de elementos interactivos (`InkWell` + `Checkbox` de alto contraste, altura mínima `48 dp`). Al tocar cualquier fila, se invoca `controller.togglePlanStep(stepId, hoy)` y se tacha suavemente o resalta como verificado.
4. **Barra Inferior de Acciones de Cierre (`DictamenActionFooter`) — *(Cubre `RF-04.5`)*:**
   - Fija en la parte inferior de la vista con dos botones de `48-52 dp` de alto:
     - **Botón Primario (`Consultar a Brixy IA`):** Pasa el `contextPayload` al controlador global y cambia automáticamente a la pestaña **Agente IA (`HU-06`)**.
     - **Botón Secundario Destacado (`Guardar Dictamen`):** Persiste el dictamen en `LocalDictamenRepository`, cambia a estado `"Dictamen Guardado en Dispositivo"` y muestra confirmación visual.

---

## 5. Decisiones Técnicas Justificadas (y Alternativa Descartada)

| # | Decisión Técnica Elegida | Justificación (Constitución y Campo) | Alternativa Descartada y Por Qué | RF Cubiertos |
| :--- | :--- | :--- | :--- | :--- |
| **DT-04.1** | **Renderizar el Dictamen como sub-estado dentro de la pestaña `Historial` (`index: 1`) en lugar de una ruta modal aislada sobre la cámara** | Cumple literalmente la `HU-04` (*"que tras escanear o subir una foto la aplicación me dirija a la sección de Historial mostrando el informe de Dictamen"*) y permite que el botón de retroceso lleve directamente al listado de Historial (`HU-05`). | **Alternativa descartada:** Abrir un `Dialog` modal encima de la pestaña `Escáner`. Descartada porque incumple el flujo de navegación hacia `Historial` pedido en la HU-04 y deja la cámara montada detrás. | `RF-04.1` |
| **DT-04.2** | **Estado borrador (*Draft Preview*) con guardado explícito mediante el botón `Guardar Dictamen`** | Permite al viticultor revisar el diagnóstico o consultarlo con Brixy antes de decidir si vale la pena conservarlo en la memoria flash del dispositivo. | **Alternativa descartada:** Guardar silenciosamente en disco todas las fotos escaneadas sin preguntar. Descartada porque la HU-04 exige *"permita decidir si guardarlo localmente o consultarlo con Brixy, para revisar el diagnóstico antes de conservarlo"*. | `RF-04.5` |
| **DT-04.3** | **Transferencia de contexto tipado (`BrixyConsultationContextDto`) hacia `HU-06`** | Evita que el agricultor tenga que escribir en el teclado el nombre científico del hongo, el lote y el porcentaje de severidad cuando quiere pedir dosis o tratamiento a Brixy. | **Alternativa descartada:** Navegar a la pestaña `Agente IA` en blanco obligando al usuario a copiar y pegar los datos del dictamen. Descartada por mala experiencia en campo. | `RF-04.5` |

---

## 6. Estrategia de Tests (`node --test` + `flutter test`)

### 6.1. Validación de Contratos y Lógica Pura con `node --test`
- **Archivo ejecutable:** `apps/mobile/specs/spec-004-informe-dictamen-flujo-guardado/contracts/dictamen_logic.test.mjs`
- **Comando:** `node --test "e:\cepal ai sdd\cepal-ai\apps\mobile\specs\spec-004-informe-dictamen-flujo-guardado\contracts\dictamen_logic.test.mjs"`
- **Casos de prueba cubiertos:**
  1. **[Test `RF-04.1`, `RF-04.2`]** `ConstruirMapaInformeDictamen` con `hoy = "2026-11-28T12:00:00-04:00"` formatea la etiqueta `"Hoy · 11:45"`, fija `cacheWidthPx = 480` y asigna el semáforo correcto para `sana`, `alerta` y `critico`.
  2. **[Test `RF-04.3`]** Verifica que `clinicalResults` exponga nombre común, nombre científico, métrica de confianza IA, métrica de severidad y las tarjetas de *Agente Causal* y *Síntomas Observados*.
  3. **[Test `RF-04.4`]** `toggleManagementPlanStep` marca y desmarca pasos del plan de manejo agronómico actualizando `progressLabel` (`"1/3 verificados"`) con timestamp `hoy`.
  4. **[Test `RF-04.5`]** `markDictamenAsSavedLocally` cambia `isSavedLocally` a `true` y `buildBrixyContextFromDictamen` incluye patógeno, confianza, severidad y lote en el payload para Brixy IA.

### 6.2. Pruebas de Widgets en Flutter (`flutter test`)
- **Archivo:** `apps/mobile/test/ui/dictamen/dictamen_report_view_test.dart`
- Verifica la visualización de todos los campos clínicos, la interacción con los checkboxes del Plan de Manejo Agronómico, el botón `Guardar Dictamen` y la redirección a Brixy IA con contexto.
