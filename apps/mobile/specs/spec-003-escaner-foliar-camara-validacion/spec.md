# SPEC-003: Escáner Foliar con Controles de Cámara, Galería y Validación Visual (HU-03)

- **ID de Historia de Usuario:** `HU-03`
- **Módulo:** `apps/mobile` (`ui/scanner/`, `domain/scanner/`, `controllers/foliar_scanner_controller.dart`)
- **Alcance Jurisdiccional:** Exclusivamente Frontend (`apps/mobile/`). Cumple con `apps/AGENTS.md` y `apps/mobile/docs/constitution.md`.

---

## 1. Objetivo y Contexto de Campo

> **Historia de Usuario (HU-03):**
> **Como** usuario en campo, **quiero** encuadrar una hoja de vid en el visor con indicadores de luz y progreso, ajustar parámetros de cámara o cargar una foto desde la galería, **para** ejecutar el análisis fitosanitario local sin conexión.

### Contexto Operativo (Viticultura / Terreno)
El escáner foliar es el punto de entrada crítico en el parral. En dispositivos antiguos con poca RAM y cámaras de gama básica, el visor debe ser sumamente fluido, guiar al viticultor para que encuadre una sola hoja de vid a 15–20 cm con buena iluminación, comprimir la imagen inmediatamente tras el disparo o carga de galería, ejecutar el análisis fitosanitario local sin red y redirigir automáticamente al dictamen en la pestaña Historial (`HU-04`).

---

## 2. Requisitos Funcionales y de Interfaz (UI/UX)

### 2.1. Visor de Captura y Retroalimentación Visual
- **Marco de Encuadre Centrado:**
  - Superposición vectorial ligera (`CustomPainter` sin `BackdropFilter`) centrada sobre la vista previa de cámara, delimitando el área objetivo donde debe ubicarse la hoja de vid.
  - Esquinas vectoriales de alto contraste (Verde/Blanco en condición óptima; Ámbar cuando la luz es insuficiente o hay advertencia de encuadre).
- **Etiquetas Superiores de Estado (*Status Pills*):**
  - Píldoras de alto contraste (fondo sólido opaco, sin desenfoque) en la parte superior del visor:
    1. `Visor Activo` (o `Modo Simulación / Galería` si el dispositivo no tiene cámara activa).
    2. `Luz Óptima` (o `Luz Baja · Activar Flash` / `Contraluz Detectado`).
- **Indicador de Progreso durante el Análisis:**
  - Cuando se captura o selecciona una imagen, el visor congela la vista previa Comprimida (liberando el stream de cámara), muestra una barra o indicador de progreso claro con las etapas:
    - `1. Comprimiendo imagen foliar...`
    - `2. Validando hoja de vid...`
    - `3. Ejecutando modelo fitosanitario local...`
- **Recordatorio Fitosanitario Permanente:**
  - Banner inferior dentro del visor con icono vectorial de hoja y texto claro: *"Enfoque únicamente hojas de vid (haz o envés a 15–20 cm)"*.

### 2.2. Controles Inferiores de Acción
Barra de controles ergonómica pensada para el pulgar (operación con una sola mano en campo):
1. **Botón Secundario Izquierdo — *Galería*:**
   - Icono vectorial lineal de imagen/galería (`52x52 dp`), etiqueta accesible `"Galería"`. Permite seleccionar una foto almacenada en el teléfono.
2. **Botón Obturador Central Destacado — *Capturar Foto*:**
   - Botón circular primario de gran tamaño (`72x72 dp`), borde de alto contraste e icono vectorial de obturador/escáner foliar al centro. Deshabilitado durante el estado `Analyzing` para evitar disparos dobles.
3. **Botón Secundario Derecho — *Ajustes de Cámara*:**
   - Icono vectorial lineal de ajustes/parámetros (`52x52 dp`). Abre un panel inferior ligero (*Bottom Sheet* sin blur) o barra de control rápido para:
     - **Flash:** `Apagado`, `Automático`, `Encendido (Antorcha)`.
     - **Zoom:** Selector discreto (`1.0x`, `1.5x`, `2.0x`) para acercar lesiones de Oídio/Mildiu sin perder estabilidad.
     - **Parámetros de Captura:** Selector de Cuartel/Lote predeterminado (ej. `Cuartel Norte - Lote 04`) y cara de la hoja (`Haz` / `Envés`).

---

## 3. Máquina de Estados de UI (`FoliarScannerState`)

```
[Idle / Initializing] --> [PreviewActive (Visor Activo + Luz Óptima/Baja)]
                                |                         |
                     (Obturador / Galería)       (Botón Ajustes Der.)
                                v                         v
                       [CapturingAndCompressing]  [CameraSettingsOpen]
                                |
                                v
                       [ValidatingVineLeaf] --> (No es hoja / Borrosa) --> [ValidationError]
                                |
                          (Hoja válida)
                                v
                       [AnalyzingLocalModel] (Progreso 0%..100%)
                                |
                                v
                       [AnalysisCompleteRedirect] --> Navega a HU-04 (Pestaña Historial + Dictamen)
```

| Estado | Descripción | Comportamiento Visual |
| :--- | :--- | :--- |
| `ScannerInitializing` | Solicitando permisos o inicializando sensor en resolución media (`ResolutionPreset.medium`). | Marco centrado visible con texto `"Iniciando visor foliar..."`. |
| `ScannerPreviewActive` | Cámara lista encuadrando en tiempo real. | Etiquetas `Visor Activo` y `Luz Óptima`, marco centrado, recordatorio de enfocar solo hojas de vid y los 3 botones inferiores habilitados. |
| `CameraSettingsModal` | El usuario abrió el botón derecho de ajustes. | Controles táctiles grandes para Flash (`Off/Auto/On`), Zoom (`1x/1.5x/2x`) y Lote/Cara de hoja. |
| `CompressingImage` | Redimensionando imagen a máx. `800x800 px` (JPEG 80%) y liberando buffer RAW. | Vista previa estática, botón obturador bloqueado, indicador de progreso al `30%`. |
| `AnalyzingFoliarSample` | Evaluando imagen en el motor local offline (o `MockScannerRepository`). | Indicador de progreso (`65% -> 100%`) con mensaje `"Analizando patologías en hoja de vid..."`. |
| `ValidationWarning` | La imagen está demasiado oscura, borrosa o no parece una hoja de vid. | Tarjeta de alerta de alto contraste con opciones: `Reintentar captura` o `Analizar de todos modos`. |
| `ScannerAnalysisSuccess` | Dictamen generado con éxito. | Dispara callback hacia `AppShellController` para cambiar a la pestaña **Historial** abriendo inmediatamente el **Informe de Dictamen (`HU-04`)**. |

---

## 4. Contratos de Datos y Modelos de Dominio (DTO / JSON Schema)

### 4.1. Parámetros de Captura y Entrada al Escáner (`FoliarCaptureRequestDto`)
```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "FoliarCaptureRequestDto",
  "type": "object",
  "required": [
    "captureId",
    "source",
    "compressedImagePath",
    "imageWidth",
    "imageHeight",
    "fileSizeBytes",
    "lightingCondition",
    "cameraParameters",
    "capturedAtIso"
  ],
  "properties": {
    "captureId": { "type": "string", "example": "CAP-20261128-001" },
    "source": { "type": "string", "enum": ["camera_shutter", "gallery_picker"] },
    "compressedImagePath": { "type": "string", "example": "/data/user/0/org.cepal.ai/cache/leaf_800x800.jpg" },
    "imageWidth": { "type": "integer", "maximum": 1024, "example": 800 },
    "imageHeight": { "type": "integer", "maximum": 1024, "example": 800 },
    "fileSizeBytes": { "type": "integer", "maximum": 350000, "example": 142000 },
    "lightingCondition": {
      "type": "string",
      "enum": ["optimal_light", "low_light", "harsh_shadow_warning"],
      "example": "optimal_light"
    },
    "cameraParameters": {
      "type": "object",
      "required": ["flashMode", "zoomLevel", "leafSide", "blockCode", "lotCode"],
      "properties": {
        "flashMode": { "type": "string", "enum": ["off", "auto", "torch"] },
        "zoomLevel": { "type": "number", "enum": [1.0, 1.5, 2.0] },
        "leafSide": { "type": "string", "enum": ["upper_surface_haz", "underside_enves"] },
        "blockCode": { "type": "string", "example": "Cuartel Norte" },
        "lotCode": { "type": "string", "example": "Lote 04" }
      }
    },
    "capturedAtIso": { "type": "string", "format": "date-time" }
  }
}
```

---

## 5. Arquitectura y Separación de Capas (Clean UI)

1. **`domain/scanner/`:**
   - Entidades: `CameraSettings`, `LightingStatus`, `FoliarCaptureRequest`, `LeafValidationResult`.
   - Interfaces:
     - `ImageCompressorService`: Redimensiona y comprime fotos antes de pasarlas al modelo o UI.
     - `FoliarScannerRepository`: Ejecuta la validación visual y produce un borrador de `DictamenReport` (`HU-04`).
2. **`data/scanner/`:**
   - `MockFoliarScannerRepository`: Simula en modo offline la validación de luz, el progreso por etapas y la generación determinista o seleccionable de dictámenes (*Mildiu*, *Oídio*, *Botrytis*, *Hoja Sana*) para pruebas completas de UI sin hardware de cámara real o en emuladores antiguos.
3. **`controllers/scanner/`:**
   - `FoliarScannerController`: Administra `flashMode`, `zoomLevel`, estado de luz (`Luz Óptima`), progreso de análisis y ciclo de vida estricto del sensor (`pausePreview()`, `resumePreview()`, `dispose()`).
4. **`ui/scanner/`:**
   - `FoliarScannerScreen`:
     - `ScannerViewportOverlay`: Marco centrado + píldoras superiores (`Visor Activo`, `Luz Óptima`) + recordatorio de enfocar hojas de vid.
     - `ScannerAnalysisProgressOverlay`: Barra de progreso con porcentaje y etapa actual.
     - `ScannerBottomControlBar`: Botón izquierdo (`Galería`), obturador central (`Capturar`) y botón derecho (`Ajustes de Cámara`).
     - `CameraSettingsBottomSheet`: Panel ligero para flash, zoom y cuartel/lote.

---

## 6. Reglas de Rendimiento y Ergonomía en Campo (Constitución Art. IV y V)

- **Gestión de Cámara en Dispositivos Antiguos:**
  - Configurar el sensor siempre en `ResolutionPreset.medium` (o máximo `720p`) con `enableAudio: false` (ahorra permisos de micrófono y memoria).
  - Implementar `WidgetsBindingObserver`: si la app pasa a segundo plano (`AppLifecycleState.inactive` o `paused`) o el usuario cambia a las pestañas *Historial*, *Agente IA* o *Riego*, el controlador **debe liberar o pausar inmediatamente la cámara**.
- **Compresión Inmediata:** Jamás mantener el `XFile` original de 12MP en memoria al navegar hacia `HU-04`.

---

## 7. Criterios de Aceptación y Pruebas (Verification & Testing)

- [ ] **CA-01 (Visor y Etiquetas):** El visor muestra el marco de encuadre centrado, las etiquetas superiores `Visor Activo` y `Luz Óptima`, y el recordatorio explícito de enfocar únicamente hojas de vid.
- [ ] **CA-02 (Controles Inferiores Exactos):** En la zona inferior se ubican: a la izquierda el botón de `Galería`, al centro el botón obturador destacado, y a la derecha el botón de `Ajustes de cámara` (flash, zoom y parámetros).
- [ ] **CA-03 (Progreso y Transición a HU-04):** Al capturar una foto o cargar desde galería, se muestra el indicador de progreso de análisis y, al finalizar, la aplicación redirige automáticamente a la sección `Historial` abriendo el informe de `Dictamen` (`HU-04`).
- [ ] **CA-04 (Liberación de Recursos):** Al cambiar de pestaña o desmontar `FoliarScannerScreen`, `dispose()` libera los controladores sin fugas de memoria.
- [ ] **CA-05 (Widget Tests):** Prueba automatizada en `test/ui/scanner/foliar_scanner_screen_test.dart` validando disparo de obturador, carga de galería, apertura del panel de flash/zoom y redirección al dictamen.
