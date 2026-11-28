# PLAN-002: Plan Técnico de Implementación — Panel Lateral de Referencia, Diagnóstico Offline y Soporte (HU-02)

- **Especificación Base:** `apps/mobile/specs/spec-002-panel-lateral-referencia-soporte/spec.md`
- **Constitución Aplicada:** `apps/mobile/docs/constitution.md` (Artículos I al VI)
- **Alcance:** Exclusivamente Frontend (`apps/mobile/`). Cero código de producción escrito en esta fase.

---

## 0. Matriz de Requisitos Funcionales (RF) de `SPEC-002`

| Código RF | Descripción del Requisito Funcional (derivado de HU-02 / SPEC-002) | Criterio de Aceptación |
| :--- | :--- | :--- |
| **RF-02.1** | Cabecera del panel lateral con marca Cepal vectorial, botón de retorno (`48x48 dp`) y vista/desplegable de **Catálogo de Enfermedades** (*Mildiu*, *Oídio*, *Botrytis* y referencia de *Hoja Sana* con síntomas visuales clave). | `CA-01` |
| **RF-02.2** | Panel de **Diagnóstico Offline y Almacenamiento**: indicadores de estado del *Modelo local foliar (`Activo offline`)*, estado de *Conexión Brixy IA* y contador de informes guardados en el dispositivo. | `CA-02` |
| **RF-02.3** | Acción interactiva para **Liberar caché temporal** que elimina archivos temporales y limpia la caché de imágenes en RAM sin borrar los informes guardados por el viticultor. | `CA-02`, `CA-05` |
| **RF-02.4** | Sección de **Guía de Captura en Campo** con las 3 recomendaciones ilustradas con iconos vectoriales lineales (iluminación óptima sin sombras duras, encuadre centrado a 15–20 cm, enfoque nítido con revisión del envés). | `CA-03` |
| **RF-02.5** | Sección de **Soporte y Configuración** con botón *Contactar soporte agronómico* y desplegable para configurar/validar localmente la *Clave de API / Asistente en línea* sin exponerla en texto plano. | `CA-04` |

---

## 1. Archivos a Crear o Modificar y su Responsabilidad

| Ruta del Archivo | Acción | Capa (Art. III) | Responsabilidad Única | RF Cubiertos |
| :--- | :--- | :--- | :--- | :--- |
| `apps/mobile/lib/domain/drawer/disease_catalog_entry.dart` | Crear | Dominio | Entidades inmutables `DiseaseCatalogEntry` (*Mildiu*, *Oídio*, *Botrytis*, *Hoja Sana*) y `CaptureGuideline` (las 3 recomendaciones de campo). | `RF-02.1`, `RF-02.4` |
| `apps/mobile/lib/domain/drawer/offline_system_status.dart` | Crear | Dominio | Entidad inmutable `OfflineSystemStatus` (estado del modelo foliar local, estado Brixy IA, conteo de informes, bytes de caché temporal y timestamp de verificación). | `RF-02.2`, `RF-02.3`, `RF-02.5` |
| `apps/mobile/lib/domain/drawer/drawer_pure_logic.dart` | Crear | Dominio | Funciones puras de cálculo de liberación de caché, enmascaramiento/validación de API Key, vigencia del diagnóstico local con `"hoy"` como parámetro y construcción del mapa del catálogo. | `RF-02.1` a `RF-02.5` |
| `apps/mobile/lib/domain/drawer/system_reference_repository.dart` | Crear | Dominio | Interfaz abstracta `SystemReferenceRepository` (`getDiagnosticsAndCatalog()`, `clearTemporaryCache()`, `saveApiKeyConfig()`). | `RF-02.1` a `RF-02.5` |
| `apps/mobile/lib/data/drawer/mock_system_reference_repository.dart` | Crear | Datos | Implementación `MockSystemReferenceRepository` con las 4 fichas fitosanitarias completas, las 3 guías de captura y simulación realista de almacenamiento local. | `RF-02.1` a `RF-02.5` |
| `apps/mobile/lib/controllers/drawer/reference_drawer_controller.dart` | Crear | Controlador | Gestiona `ReferenceDrawerState` (`DrawerLoading`, `DrawerLoaded`, `ClearingTempCache`, `CacheClearedSuccess`, `CatalogExpanded`, `ApiConfigSaving`) y limpia `imageCache`. | `RF-02.1`, `RF-02.2`, `RF-02.3`, `RF-02.5` |
| `apps/mobile/lib/ui/drawer/catalog_section_widget.dart` | Crear | Presentación | Widget desplegable / vista de *Catálogo de Enfermedades* con tarjetas de síntomas clave para Mildiu, Oídio, Botrytis y Hoja Sana + botón de retorno. | `RF-02.1` |
| `apps/mobile/lib/ui/drawer/offline_diagnostics_card_widget.dart` | Crear | Presentación | Tarjeta de estado `Modelo local foliar (Activo offline)`, `Conexión Brixy IA`, contador de informes y botón `Liberar caché temporal`. | `RF-02.2`, `RF-02.3` |
| `apps/mobile/lib/ui/drawer/field_capture_guide_widget.dart` | Crear | Presentación | Bloque `const` con las 3 recomendaciones de captura en campo e iconografía vectorial lineal. | `RF-02.4` |
| `apps/mobile/lib/ui/drawer/support_and_api_config_widget.dart` | Crear | Presentación | Botón `Contactar soporte agronómico` y desplegable con `TextField(obscureText: true)` para la clave de API. | `RF-02.5` |
| `apps/mobile/lib/ui/drawer/cepal_reference_drawer.dart` | Crear | Presentación | Contenedor lateral principal (`Drawer`) que integra la cabecera con botón de retorno y las 4 secciones de `HU-02`. | `RF-02.1` a `RF-02.5` |
| `apps/mobile/specs/spec-002-panel-lateral-referencia-soporte/contracts/drawer_logic_contract.mjs` | Crear | Verificación Contract-First | Módulo puro de validación de lógica y mapa del panel lateral ejecutable con `node --test`. | `RF-02.1` a `RF-02.5` |
| `apps/mobile/test/ui/drawer/reference_drawer_test.dart` | Crear | Testing | Pruebas unitarias y de widgets en Flutter verificando `CA-01` a `CA-05`. | `RF-02.1` a `RF-02.5` |

---

## 2. Funciones Puras de Lógica de Dominio (con `"hoy"` como parámetro)

1. **`computeCacheClearTransition(currentStatusDto, hoy)`** — *(Cubre `RF-02.2`, `RF-02.3`)*
   - **Entrada:** `currentStatusDto` (`savedReportsCount`, `tempCacheSizeBytes`), `hoy` (timestamp ISO actual).
   - **Salida:** `{ nextTempCacheSizeBytes: 0, freedMegabytesLabel: String, savedReportsCountPreserved: int, clearedAtIso: hoy }`.
   - **Regla Invariante:** Garantiza matemáticamente que `savedReportsCountPreserved == currentStatusDto.savedReportsCount` (jamás borra dictámenes guardados) y formatea los megabytes liberados (ej. `"4.0 MB liberados"`).

2. **`evaluateOfflineReadinessStatus(diagnosticsDto, hasNetworkSignal, hoy)`** — *(Cubre `RF-02.2`, `RF-02.5`)*
   - **Entrada:** `diagnosticsDto`, `hasNetworkSignal` (`bool`), `hoy`.
   - **Salida:** `{ foliarModelBadge: 'Activo offline' | 'Error', brixyStatusLabel: String, lastCheckedLabel: String, canDiagnoseInField: bool }`.
   - **Regla:** Aunque `hasNetworkSignal` sea `false`, si `foliarModelStatus.isReadyOffline == true`, `canDiagnoseInField` es `true` y `foliarModelBadge` es `"Activo offline"`. Si además hay clave de API guardada pero no hay red en `hoy`, el estado de Brixy muestra `"Modo Offline · Base Local Activa (API lista para reconexión)"`.

3. **`validateAndMaskApiKey(rawInput, hoy)`** — *(Cubre `RF-02.5`)*
   - **Entrada:** `rawInput` (`String`), `hoy`.
   - **Salida:** `{ isValid: bool, maskedPreview: String, updatedAtIso: hoy, errorMessage: String? }`.
   - **Regla:** Rechaza cadenas vacías o menores a 12 caracteres sin exponer nunca el valor completo (ej. devuelve `"••••••••••••A9F2"`), cumpliendo la regla de seguridad de `AGENTS.md`.

4. **`buildPathologyCatalogMap(catalogEntries, selectedFilterId, hoy)`** — *(Cubre `RF-02.1`, `RF-02.4`)*
   - **Entrada:** `catalogEntries`, `selectedFilterId`, `hoy`.
   - **Salida:** Mapa indexado con las 4 entradas obligatorias (`mildiu`, `oidio`, `botrytis`, `healthy`) con sus síntomas en haz/envés, nivel de riesgo semafórico y clave de icono vectorial.

---

## 3. Algoritmo del Mapa en Pseudocódigo

Construye el **Mapa de Referencia, Diagnóstico y Catálogo (`ReferenceDrawerViewModelMap`)** que alimenta el panel lateral *(Cubre `RF-02.1`, `RF-02.2`, `RF-02.3`, `RF-02.4`, `RF-02.5`)*:

```text
ALGORITMO ConstruirMapaPanelLateral(dto, isCatalogExpanded, isApiSectionExpanded, hasNetwork, hoy)
  ENTRADA:
    dto: OfflineDiagnosticsAndCatalogDto
    isCatalogExpanded: Booleano (vista desplegada del Catálogo de Enfermedades)
    isApiSectionExpanded: Booleano (sección desplegable de Clave de API)
    hasNetwork: Booleano (estado de red actual)
    hoy: Timestamp ISO-8601 del instante actual

  SALIDA:
    mapaDrawer: Mapa jerárquico inmutable listo para pintar las 4 secciones de HU-02

  INICIO
    // 1. Indexar Catálogo Fitosanitario por ID con semáforo de contraste [RF-02.1]
    mapaCatalogo <- MAPA_VACIO()
    ordenPatologias <- ["mildiu", "oidio", "botrytis", "healthy"]

    PARA CADA patologia EN dto.diseaseCatalog HACER
      colorSemaforo <- SEGUN patologia.riskLevel:
        "healthy"  -> { "bg": "#E8F5EE", "fg": "#16603B", "badge": "Referencia Sana" }
        "alert"    -> { "bg": "#FEF4E2", "fg": "#7A4800", "badge": "Riesgo Alerta" }
        "critical" -> { "bg": "#FDECEA", "fg": "#912018", "badge": "Riesgo Alto" }
      FIN SEGUN

      mapaCatalogo[patologia.id] <- CREAR_MAPA(
        "id": patologia.id,
        "commonName": patologia.commonName,
        "scientificName": patologia.scientificName,
        "symptoms": patologia.keyVisualSymptoms,
        "leafSideFocus": patologia.leafSideFocus,
        "semaphore": colorSemaforo,
        "vectorIconKey": "leaf_pathology_" + patologia.id + "_vector"
      )
    FIN PARA

    // 2. Calcular Diagnóstico Offline y Almacenamiento respecto a "hoy" [RF-02.2, RF-02.3]
    mbTemporales <- RedondearDecimales(dto.tempCacheSizeBytes / 1048576.0, 1)
    puedeLimpiarCache <- (dto.tempCacheSizeBytes > 0)

    estadoBrixy <- EvaluarConexionBrixy(dto.brixyConnectionStatus, hasNetwork, hoy)

    mapaDiagnostico <- CREAR_MAPA(
      "foliarModel": {
        "statusLabel": dto.foliarModelStatus.isReadyOffline ? "Activo offline" : "No disponible",
        "version": dto.foliarModelStatus.modelVersion,
        "isHealthy": dto.foliarModelStatus.isReadyOffline,
        "checkedAtIso": hoy
      },
      "brixyConnection": estadoBrixy,
      "storage": {
        "savedReportsCount": dto.savedReportsCount,
        "savedReportsLabel": dto.savedReportsCount + " informes guardados",
        "tempCacheSizeLabel": mbTemporales + " MB en caché temporal",
        "canClearTempCache": puedeLimpiarCache,
        "clearButtonLabel": puedeLimpiarCache ? "Liberar caché temporal (" + mbTemporales + " MB)" : "Caché temporal limpia (0 MB)"
      }
    )

    // 3. Indexar las 3 Recomendaciones de Guía de Captura en Campo [RF-02.4]
    mapaGuiaCaptura <- LISTA_VACIA()
    PARA CADA guia EN dto.captureGuidelines HACER
      AGREGAR A mapaGuiaCaptura CREAR_MAPA(
        "stepNumber": Longitud(mapaGuiaCaptura) + 1,
        "title": guia.title,
        "description": guia.description,
        "vectorIconKey": guia.vectorIconKey // sun_optimal_light, frame_15_20_cm, leaf_underside_focus
      )
    FIN PARA

    // 4. Construir sección de Soporte y Configuración de API [RF-02.5]
    mapaSoporte <- CREAR_MAPA(
      "supportActionLabel": "Contactar soporte agronómico",
      "supportVectorIconKey": "headset_agronomy_vector",
      "isApiExpanded": isApiSectionExpanded,
      "hasApiKeyConfigured": dto.brixyConnectionStatus.hasApiKeyConfigured
    )

    RETORNAR CREAR_MAPA(
      "evaluatedAtIso": hoy,
      "header": { "brandTitle": "Cepal", "returnButtonA11y": "Cerrar panel lateral y volver", "minTouchDp": 48 },
      "isCatalogExpanded": isCatalogExpanded,
      "catalogById": mapaCatalogo,
      "catalogOrderedIds": ordenPatologias,
      "offlineDiagnostics": mapaDiagnostico,
      "captureGuideSteps": mapaGuiaCaptura,
      "supportAndApi": mapaSoporte
    )
  FIN
```

---

## 4. Cómo se Pinta en la Interfaz (Renderizado Flutter UI)

1. **Contenedor del Panel Lateral (`CepalReferenceDrawer`) — *(Cubre `RF-02.1`)*:**
   - `Drawer` con ancho adaptativo (`min(MediaQuery.size.width * 0.88, 360.0)`), superficie opaca de alto contraste (`#FFFFFF` en modo sol, `#14221C` en modo bodega) y `SafeArea`.
   - En la parte superior fija: Cabecera con icono vectorial Cepal, título `"Referencia y Diagnóstico"` y botón derecho de retorno (`IconButton` de `48x48 dp` con icono vectorial de flecha/cierre que ejecuta `Navigator.of(context).pop()`).
2. **Sección 1: Catálogo de Enfermedades (`CatalogSectionWidget`) — *(Cubre `RF-02.1`)*:**
   - Tarjeta desplegable o vista con botón de retorno que enumera las 4 fichas de referencia (`Mildiu`, `Oídio`, `Botrytis`, `Hoja Sana`).
   - Cada ficha pinta una insignia semafórica (`Referencia Sana` en verde, `Riesgo Alerta` en ámbar, `Riesgo Alto` en rojo), nombre común en negrita (`16 sp`), nombre científico, foco de inspección (`Haz` / `Envés`) y lista de síntomas visuales clave con iconos vectoriales lineales.
3. **Sección 2: Diagnóstico Offline y Almacenamiento (`OfflineDiagnosticsCardWidget`) — *(Cubre `RF-02.2`, `RF-02.3`)*:**
   - Tarjeta con borde sólido `1px`:
     - Fila 1: Icono vectorial de chip local + `"Modelo local foliar"` -> Píldora verde `"Activo offline"`.
     - Fila 2: Icono vectorial de enlace Brixy + `"Conexión Brixy IA"` -> Estado actual (`Modo Local / En línea`).
     - Fila 3: Icono vectorial de carpeta local + Contador `"18 informes guardados"`.
     - Botón inferior de ancho completo (`minHeight: 48 dp`): `"Liberar caché temporal"`. Al pulsarlo invoca `controller.clearTemporaryCache(hoy)` y `PaintingBinding.instance.imageCache.clear()`, mostrando un `SnackBar` con los MB liberados.
4. **Sección 3: Guía de Captura en Campo (`FieldCaptureGuideWidget`) — *(Cubre `RF-02.4`)*:**
   - Tres filas `const` con icono vectorial lineal a la izquierda (`36x36 dp` en contenedor circular de acento suave) y texto explicativo a la derecha:
     1. *Iluminación óptima sin sombras duras*.
     2. *Encuadre centrado a 15–20 cm*.
     3. *Enfoque nítido con revisión del envés*.
5. **Sección 4: Soporte y Configuración (`SupportAndApiConfigWidget`) — *(Cubre `RF-02.5`)*:**
   - Botón `OutlinedButton.icon` (`minHeight: 48 dp`) para `"Contactar soporte agronómico"`.
   - Bloque desplegable `"Clave de API / Asistente en línea"` con `TextField(obscureText: true)` y botón `"Guardar clave"`.

---

## 5. Decisiones Técnicas Justificadas (y Alternativa Descartada)

| # | Decisión Técnica Elegida | Justificación (Constitución y Campo) | Alternativa Descartada y Por Qué | RF Cubiertos |
| :--- | :--- | :--- | :--- | :--- |
| **DT-02.1** | **Catálogo Fitosanitario basado en Vectores y Texto Estructurado (Sin galería de fotos RAW embebidas)** | Mantiene el APK ultraligero (< 15 MB) y evita decodificar múltiples bitmaps en RAM cuando el viticultor abre el Drawer con la cámara de fondo (Art. IV.2). | **Alternativa descartada:** Empaquetar 20 fotografías PNG/JPEG de alta resolución en `assets/` para el catálogo del Drawer. Descartada porque infla el APK y provoca `OutOfMemoryError` en dispositivos antiguos. | `RF-02.1`, `RF-02.4` |
| **DT-02.2** | **Separación estricta entre `tempCacheSizeBytes` y `savedReportsCount`** | El viticultor en campo necesita liberar memoria RAM y archivos residuales de cámara sin temor a perder los dictámenes fitosanitarios que decidió guardar (`HU-04`). | **Alternativa descartada:** Un botón único de "Borrar todos los datos de la app". Descartada porque destruiría el trabajo de monitoreo acumulado en el campo sin red (viola Art. V.1). | `RF-02.2`, `RF-02.3` |
| **DT-02.3** | **Enmascaramiento inmediato de API Key en dominio (`validateAndMaskApiKey`)** | Protege credenciales en pantalla (por si hay terceros mirando en campo) y evita que se imprima en logs o estados de depuración (`AGENTS.md`). | **Alternativa descartada:** Guardar y mostrar la API Key en un `TextField` de texto plano persistente. Descartada por vulnerabilidad de seguridad. | `RF-02.5` |

---

## 6. Estrategia de Tests (`node --test` + `flutter test`)

### 6.1. Validación de Contratos y Lógica Pura con `node --test`
- **Archivo ejecutable:** `apps/mobile/specs/spec-002-panel-lateral-referencia-soporte/contracts/drawer_logic.test.mjs`
- **Comando:** `node --test "e:\cepal ai sdd\cepal-ai\apps\mobile\specs\spec-002-panel-lateral-referencia-soporte\contracts\drawer_logic.test.mjs"`
- **Casos de prueba cubiertos:**
  1. **[Test `RF-02.1`]** `ConstruirMapaPanelLateral` incluye exactamente las 4 entradas del catálogo (`mildiu`, `oidio`, `botrytis`, `healthy`) con síntomas de haz y envés e iconos vectoriales sin emojis.
  2. **[Test `RF-02.2`, `RF-02.3`]** `computeCacheClearTransition` con parámetro `hoy = "2026-11-28T12:00:00-04:00"` reduce `tempCacheSizeBytes` a `0` y conserva intacto `savedReportsCount = 18`.
  3. **[Test `RF-02.4`]** Verifica que las 3 recomendaciones de la guía de captura contengan las claves vectoriales `sun_optimal_light`, `frame_15_20_cm` y `leaf_underside_focus`.
  4. **[Test `RF-02.5`]** `validateAndMaskApiKey` rechaza claves vacías/cortas y enmascara correctamente claves válidas registrando el timestamp `hoy`.

### 6.2. Pruebas de Widgets en Flutter (`flutter test`)
- **Archivo:** `apps/mobile/test/ui/drawer/reference_drawer_test.dart`
- Verifica el despliegue del Catálogo de Enfermedades, la acción del botón `"Liberar caché temporal"`, las 3 recomendaciones de captura y el formulario desplegable de Clave de API.
