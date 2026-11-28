# PLAN-003: Plan Técnico de Implementación — Escáner Foliar con Controles de Cámara, Galería y Validación Visual (HU-03)

- **Especificación Base:** `apps/mobile/specs/spec-003-escaner-foliar-camara-validacion/spec.md`
- **Constitución Aplicada:** `apps/mobile/docs/constitution.md` (Artículos I al VI)
- **Alcance:** Exclusivamente Frontend (`apps/mobile/`). Cero código de producción escrito en esta fase.

---

## 0. Matriz de Requisitos Funcionales (RF) de `SPEC-003`

| Código RF | Descripción del Requisito Funcional (derivado de HU-03 / SPEC-003) | Criterio de Aceptación |
| :--- | :--- | :--- |
| **RF-03.1** | Visor de captura con **marco de encuadre centrado**, etiquetas superiores de estado (`Visor Activo`, `Luz Óptima`) y recordatorio permanente de enfocar únicamente hojas de vid. | `CA-01` |
| **RF-03.2** | Controles inferiores de acción ergonómicos: botón izquierdo para cargar desde **Galería** (`52x52 dp`), **botón obturador central destacado** (`72x72 dp`) y botón derecho de **Ajustes de cámara** (`52x52 dp`). | `CA-02` |
| **RF-03.3** | Panel de **Ajustes de cámara** para controlar **Flash** (`Apagado`, `Automático`, `Antorcha`), **Zoom** (`1.0x`, `1.5x`, `2.0x`) y **Parámetros de captura** (Cuartel, Lote y cara de la hoja `Haz`/`Envés`). | `CA-02`, `CA-05` |
| **RF-03.4** | Preprocesamiento y validación visual local: **compresión inmediata** de la foto (máx. `800x800 px`, `< 350 KB`), liberación del buffer RAW y **barra de progreso por etapas** durante el análisis fitosanitario sin conexión. | `CA-03`, `CA-04` |
| **RF-03.5** | Al completar el análisis al 100%, **redirigir automáticamente** a la sección **Historial** abriendo el informe de **Dictamen (`HU-04`)** y pausar/liberar el sensor de cámara. | `CA-03`, `CA-04` |

---

## 1. Archivos a Crear o Modificar y su Responsabilidad

| Ruta del Archivo | Acción | Capa (Art. III) | Responsabilidad Única | RF Cubiertos |
| :--- | :--- | :--- | :--- | :--- |
| `apps/mobile/lib/domain/scanner/camera_parameters.dart` | Crear | Dominio | Entidades inmutables `CameraParameters` (`flashMode`, `zoomLevel`, `leafSide`, `blockCode`, `lotCode`) y `LightingCondition` (`optimal_light`, `low_light`, `harsh_shadow_warning`). | `RF-03.1`, `RF-03.3` |
| `apps/mobile/lib/domain/scanner/foliar_capture_request.dart` | Crear | Dominio | Entidad y DTO `FoliarCaptureRequest` que modela la imagen ya comprimida (`<= 800x800 px`, `<= 350 KB`) lista para análisis local. | `RF-03.4` |
| `apps/mobile/lib/domain/scanner/scanner_pure_logic.dart` | Crear | Dominio | Funciones puras de validación de presupuesto de imagen, evaluación de luz, cálculo del mapa de progreso por etapas y generación de metadatos de captura con `"hoy"` como parámetro. | `RF-03.1`, `RF-03.3`, `RF-03.4`, `RF-03.5` |
| `apps/mobile/lib/domain/scanner/foliar_scanner_repository.dart` | Crear | Dominio | Interfaces abstractas `ImageCompressorService` y `FoliarScannerRepository` (`compressCapture()`, `analyzeFoliarSample()`). | `RF-03.4`, `RF-03.5` |
| `apps/mobile/lib/data/scanner/mock_foliar_scanner_repository.dart` | Crear | Datos | Implementación `MockFoliarScannerRepository` que simula compresión instantánea, validación de hoja de vid y generación de un `FoliarDictamenReport` (`HU-04`) 100% offline. | `RF-03.4`, `RF-03.5` |
| `apps/mobile/lib/controllers/scanner/foliar_scanner_controller.dart` | Crear | Controlador | Gestiona `FoliarScannerState`, ciclo de vida del sensor (`WidgetsBindingObserver`: pausa en background o al cambiar de pestaña) y dispara el callback de redirección a `HU-04`. | `RF-03.1` a `RF-03.5` |
| `apps/mobile/lib/ui/scanner/scanner_viewport_overlay.dart` | Crear | Presentación | Superposición vectorial (`CustomPainter` sin blur) del marco de encuadre centrado, píldoras superiores (`Visor Activo`, `Luz Óptima`) y banner de recordatorio foliar. | `RF-03.1` |
| `apps/mobile/lib/ui/scanner/scanner_analysis_progress_overlay.dart` | Crear | Presentación | Widget ligero que pinta el porcentaje (`0%..100%`) y la etapa actual (`Comprimiendo`, `Validando hoja`, `Ejecutando modelo local`). | `RF-03.4` |
| `apps/mobile/lib/ui/scanner/scanner_bottom_control_bar.dart` | Crear | Presentación | Barra inferior con los 3 controles exactos: botón izquierdo `Galería`, obturador central `72x72 dp` y botón derecho `Ajustes de cámara`. | `RF-03.2` |
| `apps/mobile/lib/ui/scanner/camera_settings_bottom_sheet.dart` | Crear | Presentación | Hoja inferior opaca para cambiar Flash, Zoom (`1.0x`, `1.5x`, `2.0x`), Cuartel/Lote y cara de la hoja (`Haz`/`Envés`). | `RF-03.3` |
| `apps/mobile/lib/ui/scanner/foliar_scanner_screen.dart` | Crear | Presentación | Pantalla principal de la pestaña `Escáner` que integra visor, overlays y controles inferiores. | `RF-03.1` a `RF-03.5` |
| `apps/mobile/specs/spec-003-escaner-foliar-camara-validacion/contracts/scanner_logic_contract.mjs` | Crear | Verificación Contract-First | Módulo puro de lógica del escáner foliar y mapa de estados ejecutable con `node --test`. | `RF-03.1` a `RF-03.5` |
| `apps/mobile/test/ui/scanner/foliar_scanner_screen_test.dart` | Crear | Testing | Pruebas unitarias y de widgets en Flutter verificando `CA-01` a `CA-05`. | `RF-03.1` a `RF-03.5` |

---

## 2. Funciones Puras de Lógica de Dominio (con `"hoy"` como parámetro)

1. **`evaluateLightingAndViewportPills(ambientLuxEstimate, flashMode, isSensorActive, hoy)`** — *(Cubre `RF-03.1`, `RF-03.3`)*
   - **Entrada:** `ambientLuxEstimate` (valor numérico o enum de luz), `flashMode` (`'off'|'auto'|'torch'`), `isSensorActive` (`bool`), `hoy`.
   - **Salida:** `{ visorPillLabel: 'Visor Activo' | 'Visor en Pausa', lightPillLabel: 'Luz Óptima' | 'Luz Baja · Activar Flash' | 'Contraluz Detectado', frameColorHex: String, evaluatedAtIso: hoy }`.
   - **Regla:** Si la luz es óptima (o la antorcha está activa en luz baja), devuelve `lightPillLabel = "Luz Óptima"` y marco verde/blanco de alto contraste.

2. **`enforceImageCompressionBudget(rawWidth, rawHeight, rawBytes, hoy)`** — *(Cubre `RF-03.4` — Constitución Art. IV.2)*
   - **Entrada:** Dimensiones y peso original de la foto (`rawWidth`, `rawHeight`, `rawBytes`), `hoy`.
   - **Salida:** `{ targetWidth: int, targetHeight: int, targetQualityJpeg: int, maxAllowedBytes: 350000, captureId: String, compressedAtIso: hoy }`.
   - **Regla:** Escala proporcionalmente cualquier imagen mayor a `800x800 px` para que el lado mayor sea exactamente `800 px`, fija calidad JPEG al `80%` y genera un `captureId` determinista basado en `hoy` (`"CAP-20261128-..."`).

3. **`computeAnalysisStageMap(stageKey, isVineLeafValid, hoy)`** — *(Cubre `RF-03.4`, `RF-03.5`)*
   - **Entrada:** `stageKey` (`'idle' | 'compressing' | 'validating_leaf' | 'analyzing_model' | 'completed'`), `isVineLeafValid` (`bool`), `hoy`.
   - **Salida:** `{ progressPercent: int, stageLabel: String, isShutterDisabled: bool, shouldRedirectToHistoryDictamen: bool, timestampIso: hoy }`.
   - **Regla:** Durante `compressing` (`30%`), `validating_leaf` (`60%`) y `analyzing_model` (`85%`), bloquea el botón obturador (`isShutterDisabled = true`). Al llegar a `completed` (`100%`) con `isVineLeafValid == true`, activa `shouldRedirectToHistoryDictamen = true`.

4. **`cycleCameraParameter(currentParams, paramType, nextValue, hoy)`** — *(Cubre `RF-03.3`)*
   - **Entrada:** `currentParams`, `paramType` (`'flash' | 'zoom' | 'leafSide' | 'blockLot'`), `nextValue`, `hoy`.
   - **Salida:** Nuevo objeto `CameraParameters` validado (restringiendo `zoomLevel` estrictamente a `[1.0, 1.5, 2.0]` y `flashMode` a `['off', 'auto', 'torch']`).

---

## 3. Algoritmo del Mapa en Pseudocódigo

Construye el **Mapa de Estado del Visor y Análisis Foliar (`ScannerViewportStateMap`)** *(Cubre `RF-03.1`, `RF-03.2`, `RF-03.3`, `RF-03.4`, `RF-03.5`)*:

```text
ALGORITMO ConstruirMapaEscanerFoliar(sensorActive, lightingCondition, cameraParams, analysisStage, leafValidation, hoy)
  ENTRADA:
    sensorActive: Booleano (si el preview de cámara está activo)
    lightingCondition: "optimal_light" | "low_light" | "harsh_shadow_warning"
    cameraParams: { flashMode, zoomLevel, leafSide, blockCode, lotCode }
    analysisStage: "idle" | "compressing" | "validating_leaf" | "analyzing_model" | "completed"
    leafValidation: { isValidVineLeaf: Booleano, warningMessage: String? }
    hoy: Timestamp ISO-8601 del instante actual

  SALIDA:
    mapaScanner: Mapa inmutable con el estado completo del visor, progreso, controles y redirección

  INICIO
    // 1. Etiquetas superiores del visor (Status Pills) y marco centrado [RF-03.1]
    etiquetaVisor <- sensorActive ? "Visor Activo" : "Visor en Pausa"
    SEGUN lightingCondition HACER
      "optimal_light":
        etiquetaLuz <- "Luz Óptima"
        colorMarco <- "#4ADE80" // Verde alto contraste
      "low_light":
        etiquetaLuz <- (cameraParams.flashMode == "torch") ? "Luz Óptima" : "Luz Baja · Activar Flash"
        colorMarco <- (cameraParams.flashMode == "torch") ? "#4ADE80" : "#F59E0B"
      "harsh_shadow_warning":
        etiquetaLuz <- "Evitar Sombras Duras"
        colorMarco <- "#F59E0B"
    FIN SEGUN

    // 2. Calcular progreso y bloqueo de controles durante el análisis [RF-03.4]
    estaProcesando <- (analysisStage != "idle")
    SEGUN analysisStage HACER
      "idle":            progreso <- 0;   textoEtapa <- ""
      "compressing":     progreso <- 30;  textoEtapa <- "Comprimiendo imagen foliar (máx. 800x800 px)..."
      "validating_leaf": progreso <- 60;  textoEtapa <- "Validando encuadre de hoja de vid..."
      "analyzing_model": progreso <- 90;  textoEtapa <- "Ejecutando análisis fitosanitario local sin conexión..."
      "completed":       progreso <- 100; textoEtapa <- "Análisis completado. Abriendo dictamen..."
    FIN SEGUN

    // 3. Evaluar redirección automática a HU-04 (Pestaña Historial + Dictamen) [RF-03.5]
    redirigirAHistorial <- (analysisStage == "completed" Y leafValidation.isValidVineLeaf == VERDADERO)

    // 4. Mapa de Controles Inferiores (Galería, Obturador, Ajustes) [RF-03.2, RF-03.3]
    mapaControlesInferiores <- CREAR_MAPA(
      "leftGalleryButton": {
        "label": "Galería",
        "vectorIconKey": "gallery_photo_vector",
        "sizeDp": 52,
        "isEnabled": NO estaProcesando
      },
      "centerShutterButton": {
        "label": "Capturar hoja de vid",
        "vectorIconKey": "shutter_capture_leaf_vector",
        "sizeDp": 72,
        "isEnabled": NO estaProcesando
      },
      "rightSettingsButton": {
        "label": "Ajustes de cámara",
        "vectorIconKey": "camera_sliders_vector",
        "sizeDp": 52,
        "isEnabled": NO estaProcesando,
        "activeSummaryLabel": "Zoom " + cameraParams.zoomLevel + "x · " + cameraParams.blockCode + " " + cameraParams.lotCode
      }
    )

    RETORNAR CREAR_MAPA(
      "evaluatedAtIso": hoy,
      "viewport": {
        "topPills": [etiquetaVisor, etiquetaLuz],
        "centerFrame": { "guideDistanceLabel": "15–20 cm", "borderColorHex": colorMarco },
        "bottomReminderBanner": "Enfoque únicamente hojas de vid (haz o envés con nervaduras nítidas)"
      },
      "progressOverlay": {
        "isVisible": estaProcesando,
        "progressPercent": progreso,
        "stageLabel": textoEtapa
      },
      "validationWarning": {
        "hasWarning": (NO leafValidation.isValidVineLeaf),
        "message": leafValidation.warningMessage
      },
      "cameraParameters": cameraParams,
      "bottomControls": mapaControlesInferiores,
      "redirectToHistoryDictamen": redirigirAHistorial
    )
  FIN
```

---

## 4. Cómo se Pinta en la Interfaz (Renderizado Flutter UI)

1. **Lienzo del Visor (`FoliarScannerScreen` + `ScannerViewportOverlay`) — *(Cubre `RF-03.1`)*:**
   - `Stack` de fondo oscuro mate (`#0A110E`) que aloja el preview de cámara (o visor simulado offline en emulador/dispositivos sin cámara) sin aplicar ningún filtro de post-procesado.
   - **Etiquetas Superiores (`Status Pills`):** `Row` superior con `Padding(16 dp)` que pinta dos píldoras sólidas de alto contraste (`#14221C` con borde `#4ADE80` y texto `#ECFDF3`): **`Visor Activo`** y **`Luz Óptima`** (cada una con su icono vectorial lineal).
   - **Marco de Encuadre Centrado:** `CustomPaint` con un `ScannerFrameVectorPainter` que dibuja las 4 esquinas reforzadas (`3.0 dp` de grosor) de un recuadro central de `260x260 dp` y una retícula sutil indicando `15–20 cm`.
   - **Recordatorio Fitosanitario:** Píldora inferior dentro del visor con icono vectorial de hoja de vid y el texto: *"Enfoque únicamente hojas de vid"*.
2. **Overlay de Progreso durante Análisis (`ScannerAnalysisProgressOverlay`) — *(Cubre `RF-03.4`)*:**
   - Visible únicamente cuando `progressOverlay.isVisible == true`. Pinta una tarjeta central opaca de alto contraste con barra `LinearProgressIndicator` (`minHeight: 10 dp`), porcentaje numérico en `tabular-nums` (`30%`, `60%`, `90%`, `100%`) y descripción de la etapa actual.
3. **Barra Inferior de Controles (`ScannerBottomControlBar`) — *(Cubre `RF-03.2`)*:**
   - Contenedor inferior fijo (`height: 112 dp`, fondo sólido `#14221C`, borde superior `1px`):
     - **Izquierda:** Botón cuadrado/circular `52x52 dp` con icono vectorial de **Galería** y subtítulo `"Galería"`.
     - **Centro:** Botón Obturador circular destacado de `72x72 dp` (anillo exterior blanco/verde de `3 dp` y círculo interior de acción primaria).
     - **Derecha:** Botón `52x52 dp` con icono vectorial de **Ajustes de cámara** (flash, zoom y lote) y subtítulo `"Ajustes"`.
4. **Panel de Ajustes de Cámara (`CameraSettingsBottomSheet`) — *(Cubre `RF-03.3`)*:**
   - `BottomSheet` opaco con esquinas superiores redondeadas (`24 dp`) que presenta selectores segmentados de gran tamaño (`minHeight: 48 dp`) para:
     - **Flash:** `Apagado` | `Auto` | `Antorcha`
     - **Zoom:** `1.0x` | `1.5x` | `2.0x`
     - **Cara Foliar:** `Haz (Superior)` | `Envés (Inferior)`
     - **Ubicación:** Selector rápido de `Cuartel` y `Lote`.

---

## 5. Decisiones Técnicas Justificadas (y Alternativa Descartada)

| # | Decisión Técnica Elegida | Justificación (Constitución y Campo) | Alternativa Descartada y Por Qué | RF Cubiertos |
| :--- | :--- | :--- | :--- | :--- |
| **DT-03.1** | **Resolución de captura media + Compresión a `800x800 px` antes de navegar a `HU-04`** | Un tensor TFLite foliar requiere típicamente `224x224` o `512x512 px`. Redimensionar a `800x800 px` (JPEG 80%, `< 200 KB`) conserva total nitidez clínica para el viticultor y evita picos de 48 MB de RAM por bitmap RAW (Art. IV.2). | **Alternativa descartada:** Capturar en `ResolutionPreset.ultraHigh` (12MP / 4000x3000 px) y pasar el archivo RAW directo a la vista de Dictamen. Descartada porque congela la UI y cierra la app por falta de RAM en celulares antiguos. | `RF-03.4`, `RF-03.5` |
| **DT-03.2** | **Zoom discreto mediante 3 botones (`1.0x`, `1.5x`, `2.0x`) en vez de gesto Pinch-to-Zoom libre hasta `10x`** | En campo con una sola mano es difícil hacer *pinch* con dos dedos, y un zoom digital mayor a `2.0x` en teléfonos antiguos degrada la textura de las manchas de *Oídio*/*Mildiu*. | **Alternativa descartada:** Slider continuo o gesto multitáctil de 1x a 8x. Descartada por mala ergonomía a una mano (Art. V.2) y pérdida de calidad para el modelo local. | `RF-03.3` |
| **DT-03.3** | **Congelar y liberar el stream de cámara apenas se pulsa el obturador o Galería** | Libera CPU/GPU para que la compresión e inferencia local corran rápido y sin sobrecalentar el teléfono bajo el sol (Art. IV.1). | **Alternativa descartada:** Mantener el preview de cámara corriendo a 30 FPS por detrás mientras se ejecuta el análisis y se navega a `HU-04`. Descartada por consumo excesivo de batería y RAM. | `RF-03.4`, `RF-03.5` |

---

## 6. Estrategia de Tests (`node --test` + `flutter test`)

### 6.1. Validación de Contratos y Lógica Pura con `node --test`
- **Archivo ejecutable:** `apps/mobile/specs/spec-003-escaner-foliar-camara-validacion/contracts/scanner_logic.test.mjs`
- **Comando:** `node --test "e:\cepal ai sdd\cepal-ai\apps\mobile\specs\spec-003-escaner-foliar-camara-validacion\contracts\scanner_logic.test.mjs"`
- **Casos de prueba cubiertos:**
  1. **[Test `RF-03.1`]** `ConstruirMapaEscanerFoliar` con `hoy = "2026-11-28T12:00:00-04:00"` genera exactamente las píldoras `"Visor Activo"` y `"Luz Óptima"` cuando la iluminación es adecuada y el recordatorio de enfocar hojas de vid.
  2. **[Test `RF-03.2`, `RF-03.3`]** Verifica que el mapa de controles inferiores exponga `leftGalleryButton` (`52 dp`), `centerShutterButton` (`72 dp`) y `rightSettingsButton` (`52 dp`), y que `cycleCameraParameter` solo acepte zooms `1.0`, `1.5` y `2.0`.
  3. **[Test `RF-03.4`]** `enforceImageCompressionBudget` reduce una foto de `4000x3000 px` (`6 MB`) a `800x600 px` (`<= 350 KB`) sellando el `captureId` con la fecha `hoy`.
  4. **[Test `RF-03.5`]** Al pasar a `analysisStage = "completed"` con hoja válida, `redirectToHistoryDictamen` pasa a `true`.

### 6.2. Pruebas de Widgets en Flutter (`flutter test`)
- **Archivo:** `apps/mobile/test/ui/scanner/foliar_scanner_screen_test.dart`
- Verifica las etiquetas del visor, la ubicación de los 3 botones inferiores, el cambio de flash/zoom en el panel de ajustes y la redirección automática al informe de Dictamen tras capturar o elegir de galería.
