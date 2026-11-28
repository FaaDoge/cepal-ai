# TASKS-003: Desglose de Tareas — Escáner Foliar con Controles de Cámara, Galería y Validación Visual (HU-03)

- **Especificación:** `apps/mobile/specs/spec-003-escaner-foliar-camara-validacion/spec.md`
- **Plan Técnico:** `apps/mobile/specs/spec-003-escaner-foliar-camara-validacion/plan.md`
- **Estimación por tarea:** 20–30 minutos máximo (en orden estricto de dependencia).

---

## Fase 1: Dominio, Contratos y Lógica Pura

- [ ] **T-03.1 — Definir entidades `CameraParameters`, `LightingCondition` y `FoliarCaptureRequest`** *(Est: 20 min)*
  - **Archivos:** `apps/mobile/lib/domain/scanner/camera_parameters.dart`, `apps/mobile/lib/domain/scanner/foliar_capture_request.dart`
  - **RF que cubre:** `RF-03.1`, `RF-03.3`, `RF-03.4`
  - **Descripción:** Modelar los parámetros de cámara (`flashMode: off/auto/torch`, `zoomLevel: 1.0/1.5/2.0`, `leafSide: haz/enves`, `blockCode`, `lotCode`) y el DTO de captura comprimida (`<= 800x800 px`, `<= 350 KB`).
  - **Hecho cuando:** Las clases son inmutables, validan los límites de resolución/tamaño del Artículo IV.2 de la Constitución y compilan sin errores.

- [ ] **T-03.2 — Implementar funciones puras del escáner y algoritmo del mapa con parámetro `"hoy"`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/domain/scanner/scanner_pure_logic.dart`
  - **RF que cubre:** `RF-03.1`, `RF-03.2`, `RF-03.3`, `RF-03.4`, `RF-03.5`
  - **Descripción:** Implementar `evaluateLightingAndViewportPills(...)`, `enforceImageCompressionBudget(rawWidth, rawHeight, rawBytes, hoy)`, `computeAnalysisStageMap(stageKey, isVineLeafValid, hoy)`, `cycleCameraParameter(...)` y `buildFoliarScannerStateMap(...)`.
  - **Hecho cuando:** `enforceImageCompressionBudget` escala cualquier dimensión `> 800 px` a un máximo de `800 px` generando un `captureId` sellado con `hoy`, y `computeAnalysisStageMap` activa `redirectToHistoryDictamen = true` al llegar a `completed`.

- [ ] **T-03.3 — Crear contrato ejecutable y suite `node --test` para el Escáner Foliar** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/specs/spec-003-escaner-foliar-camara-validacion/contracts/scanner_logic_contract.mjs`, `apps/mobile/specs/spec-003-escaner-foliar-camara-validacion/contracts/scanner_logic.test.mjs`
  - **RF que cubre:** `RF-03.1` a `RF-03.5`
  - **Descripción:** Codificar las pruebas de contrato de `PLAN-003 §6.1` verificando etiquetas `Visor Activo` y `Luz Óptima`, presupuesto de compresión (`800x800 px`), bloqueo del obturador durante el análisis y señal de redirección a `HU-04`.
  - **Hecho cuando:** `node --test "e:\cepal ai sdd\cepal-ai\apps\mobile\specs\spec-003-escaner-foliar-camara-validacion\contracts\scanner_logic.test.mjs"` pasa con `0 fail`.

---

## Fase 2: Servicios Mock de Compresión/Escaneo y Controlador

- [ ] **T-03.4 — Implementar `FoliarScannerRepository` y `MockFoliarScannerRepository`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/domain/scanner/foliar_scanner_repository.dart`, `apps/mobile/lib/data/scanner/mock_foliar_scanner_repository.dart`
  - **RF que cubre:** `RF-03.4`, `RF-03.5`
  - **Descripción:** Simular la compresión instantánea de imagen desde obturador o galería, la validación visual de hoja de vid y la ejecución del modelo local offline que devuelve un `FoliarDictamenReport` listo para `HU-04`.
  - **Hecho cuando:** El repositorio Mock emite las etapas de progreso (`30%`, `60%`, `90%`, `100%`) y retorna un dictamen completo sin requerir red ni hardware físico de cámara en tests.

- [ ] **T-03.5 — Implementar `FoliarScannerController` con gestión estricta del ciclo de vida del sensor** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/controllers/scanner/foliar_scanner_controller.dart`
  - **RF que cubre:** `RF-03.1`, `RF-03.2`, `RF-03.3`, `RF-03.4`, `RF-03.5`
  - **Descripción:** Administrar `flashMode`, `zoomLevel`, captura desde obturador, carga desde galería, pausa automática de cámara al cambiar de pestaña o ir a background (`WidgetsBindingObserver`) y disparo del callback `onAnalysisCompletedRedirectToHistory(dictamenReport)`.
  - **Hecho cuando:** Al terminar el análisis o al recibir `isCameraActive: false` desde `AppShellController`, el stream del visor queda en pausa y `dispose()` libera todos los recursos sin fugas.

---

## Fase 3: Construcción de Componentes Visuales del Escáner

- [ ] **T-03.6 — Construir `ScannerViewportOverlay` y `ScannerAnalysisProgressOverlay`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/scanner/scanner_viewport_overlay.dart`, `apps/mobile/lib/ui/scanner/scanner_analysis_progress_overlay.dart`
  - **RF que cubre:** `RF-03.1`, `RF-03.4`
  - **Descripción:** Pintar con `CustomPainter` (sin `BackdropFilter`) el marco de encuadre centrado (`15–20 cm`), las píldoras superiores de alto contraste (`Visor Activo`, `Luz Óptima`), el recordatorio inferior de enfocar únicamente hojas de vid y el overlay de progreso por etapas (`0%..100%`).
  - **Hecho cuando:** Ambos overlays se renderizan con alto contraste solar, cero emojis y muestran claramente el progreso durante el análisis.

- [ ] **T-03.7 — Construir `ScannerBottomControlBar` y `CameraSettingsBottomSheet`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/scanner/scanner_bottom_control_bar.dart`, `apps/mobile/lib/ui/scanner/camera_settings_bottom_sheet.dart`
  - **RF que cubre:** `RF-03.2`, `RF-03.3`
  - **Descripción:** Crear la barra inferior con el botón izquierdo de `Galería` (`52x52 dp`), el botón obturador central destacado (`72x72 dp`) y el botón derecho de `Ajustes de cámara` (`52x52 dp`), junto con el panel inferior opaco para elegir Flash (`Off/Auto/Antorcha`), Zoom (`1.0x/1.5x/2.0x`), Cuartel/Lote y cara (`Haz/Envés`).
  - **Hecho cuando:** Los 3 botones están en el orden exacto de la `HU-03`, se deshabilitan mientras `isProcessing == true` y el panel de ajustes actualiza los parámetros en vivo.

- [ ] **T-03.8 — Ensamblar `FoliarScannerScreen` y conectar redirección hacia `Historial (Dictamen)`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/scanner/foliar_scanner_screen.dart`
  - **RF que cubre:** `RF-03.1` a `RF-03.5`
  - **Descripción:** Integrar visor, overlays, barra inferior y panel de ajustes en `FoliarScannerScreen`, conectando el evento de finalización de análisis con `AppShellController.redirectToHistoryWithDictamen(...)`.
  - **Hecho cuando:** Tras pulsar el obturador o cargar una imagen de galería, se visualiza el progreso y al llegar al 100% la app navega automáticamente a la pestaña `Historial` mostrando el `Dictamen` (`HU-04`).

---

## Fase 4: Verificación y Pruebas de Widgets

- [ ] **T-03.9 — Escribir y ejecutar Widget Tests de `SPEC-003`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/test/ui/scanner/foliar_scanner_screen_test.dart`
  - **RF que cubre:** `RF-03.1` a `RF-03.5`
  - **Descripción:** Validar con `flutter test` la presencia del marco centrado, las etiquetas `Visor Activo` y `Luz Óptima`, el recordatorio foliar, los botones `Galería`, `Obturador` y `Ajustes`, el cambio de zoom/flash y la redirección a Historial tras el análisis.
  - **Hecho cuando:** `flutter test test/ui/scanner/foliar_scanner_screen_test.dart` y `flutter analyze` pasan sin errores ni warnings.
