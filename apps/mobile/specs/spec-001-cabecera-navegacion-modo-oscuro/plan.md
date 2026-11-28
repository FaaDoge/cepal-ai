# PLAN-001: Plan Técnico de Implementación — Cabecera Global, Modo Oscuro y Barra de Navegación Inferior (HU-01)

- **Especificación Base:** `apps/mobile/specs/spec-001-cabecera-navegacion-modo-oscuro/spec.md`
- **Constitución Aplicada:** `apps/mobile/docs/constitution.md` (Artículos I al VI)
- **Alcance:** Exclusivamente Frontend (`apps/mobile/`). Cero código de producción escrito en esta fase.

---

## 0. Matriz de Requisitos Funcionales (RF) de `SPEC-001`

| Código RF | Descripción del Requisito Funcional (derivado de HU-01 / SPEC-001) | Criterio de Aceptación |
| :--- | :--- | :--- |
| **RF-01.1** | Barra superior fija (`56 dp` + `SafeArea`) con botón izquierdo de menú lateral (`48x48 dp`), marca central **Cepal** con icono vectorial lineal y controles derechos. | `CA-01` |
| **RF-01.2** | Alternancia instantánea entre **Modo Claro (Alto Contraste Solar)** y **Modo Oscuro (Bajo Deslumbramiento Bodega)** con icono vectorial Luna/Sol y persistencia local. | `CA-01`, `CA-02` |
| **RF-01.3** | Indicador de perfil/operador y estado de conexión (`Offline` / `Online` / `Sincronizando`) con vigencia calculada respecto a la fecha/hora actual (`hoy`). | `CA-01` |
| **RF-01.4** | Barra de navegación inferior fija con **exactamente 4 pestañas** en orden inmutable: `0: Escáner`, `1: Historial`, `2: Agente IA`, `3: Riego` usando solo iconos vectoriales lineales (cero emojis). | `CA-03` |
| **RF-01.5** | Gestión del ciclo de vida entre pestañas: pausar cámara al salir de `Escáner` o abrir Drawer, y permitir redirección programática hacia `Historial` mostrando un Dictamen (`HU-04`). | `CA-04`, `CA-05` |

---

## 1. Archivos a Crear o Modificar y su Responsabilidad

> Todos los archivos residen estrictamente dentro de `apps/mobile/` (Artículo I de la Constitución).

| Ruta del Archivo | Acción | Capa (Art. III) | Responsabilidad Única | RF Cubiertos |
| :--- | :--- | :--- | :--- | :--- |
| `apps/mobile/lib/domain/shell/cepal_main_tab.dart` | Crear | Dominio | Define el enum inmutable `CepalMainTab` (`scanner`, `history`, `aiAgent`, `irrigation`), su orden exacto (`0..3`), etiquetas visibles y claves de icono vectorial. | `RF-01.4` |
| `apps/mobile/lib/domain/shell/app_shell_preferences.dart` | Crear | Dominio | Entidad inmutable `AppShellPreferences` y DTO de estado global (`themeMode`, `activeTabIndex`, `connectionStatus`, `operatorProfile`, `lastSyncIso`). | `RF-01.2`, `RF-01.3` |
| `apps/mobile/lib/domain/shell/shell_pure_logic.dart` | Crear | Dominio | Contiene las funciones puras deterministas de lógica de navegación, alternancia de tema, pausa de cámara y cálculo de vigencia de estado con `"hoy"` como parámetro. | `RF-01.2`, `RF-01.3`, `RF-01.4`, `RF-01.5` |
| `apps/mobile/lib/domain/shell/shell_preferences_repository.dart` | Crear | Dominio | Interfaz abstracta `ShellPreferencesRepository` para lectura y guardado local del tema y perfil de operador. | `RF-01.2`, `RF-01.3` |
| `apps/mobile/lib/data/shell/mock_shell_preferences_repository.dart` | Crear | Datos | Implementación `MockShellPreferencesRepository` (Contract-First, Art. II.3) para operar y testear 100% offline sin backend. | `RF-01.2`, `RF-01.3` |
| `apps/mobile/lib/controllers/shell/app_shell_controller.dart` | Crear | Controlador | Orquesta `AppShellState` (`ShellInitial`, `ShellReady`, `DrawerOpen`, `ThemeSwitching`), expone `toggleThemeMode()`, `selectTab()` y `navigateToHistoryWithDictamen()`. | `RF-01.2`, `RF-01.4`, `RF-01.5` |
| `apps/mobile/lib/ui/theme/cepal_theme_tokens.dart` | Crear | Presentación | Define los tokens semánticos de color WCAG AAA (Sol `#F8FAF6`/`#0F291E` vs Bodega `#0D1612`/`#ECFDF3`), tipografía y bordes sólidos `1px` sin sombras ni blurs. | `RF-01.2` |
| `apps/mobile/lib/ui/shell/cepal_vector_icons.dart` | Crear | Presentación | Catálogo centralizado de trazos vectoriales lineales (`CustomPainter` / vectores puros sin emojis) para marca Cepal, Luna, Sol, Perfil y las 4 pestañas. | `RF-01.1`, `RF-01.2`, `RF-01.4` |
| `apps/mobile/lib/ui/shell/cepal_top_app_bar.dart` | Crear | Presentación | Widget `const` de cabecera fija (`56 dp`) con botón Drawer izquierdo (`48x48 dp`), marca central y botones derechos de Tema y Perfil. | `RF-01.1`, `RF-01.2`, `RF-01.3` |
| `apps/mobile/lib/ui/shell/cepal_bottom_nav_bar.dart` | Crear | Presentación | Widget `const` de barra inferior con los 4 destinos exactos (`Escáner`, `Historial`, `Agente IA`, `Riego`) y áreas táctiles `>= 48x48 dp`. | `RF-01.4` |
| `apps/mobile/lib/ui/shell/cepal_app_shell_screen.dart` | Crear | Presentación | `Scaffold` raíz que ensambla `CepalTopAppBar`, `CepalReferenceDrawer` (`HU-02`), `IndexedStack` de vistas y `CepalBottomNavBar`. | `RF-01.1`, `RF-01.4`, `RF-01.5` |
| `apps/mobile/specs/spec-001-cabecera-navegacion-modo-oscuro/contracts/shell_logic_contract.mjs` | Crear | Verificación Contract-First | Espejo puro sin dependencias de las funciones de dominio y mapa de estado para validación rápida en CLI mediante `node --test`. | `RF-01.1` a `RF-01.5` |
| `apps/mobile/test/ui/shell/app_shell_test.dart` | Crear | Testing | Pruebas de widgets y unidad en Flutter verificando `CA-01` a `CA-05`. | `RF-01.1` a `RF-01.5` |

---

## 2. Funciones Puras de Lógica de Dominio (con `"hoy"` como parámetro)

Siguiendo el Artículo III de la Constitución, toda decisión lógica se extrae de los Widgets hacia funciones puras deterministas que reciben el instante actual **`hoy`** (`DateTime hoy` / string ISO `hoy`) como parámetro explícito (nunca llaman a `DateTime.now()` internamente):

1. **`resolveNextThemeMode(currentThemeMode, hoy)`** — *(Cubre `RF-01.2`)*
   - **Entrada:** `currentThemeMode` (`'light_field_high_contrast'` | `'dark_cellar_low_glare'`), `hoy` (timestamp ISO de la acción).
   - **Salida:** Nuevo objeto inmutable `{ nextThemeMode, topBarActionIconKey: 'sun_vector' | 'moon_vector', toggledAtIso: hoy }`.
   - **Regla:** Si está en modo claro devuelve modo oscuro con icono `'sun_vector'`; si está en modo oscuro devuelve modo claro con icono `'moon_vector'`.

2. **`evaluateOperatorConnectionBadge(preferencesDto, hoy)`** — *(Cubre `RF-01.1`, `RF-01.3`)*
   - **Entrada:** `preferencesDto` (con `connectionStatus` y `lastSyncIso`), `hoy` (fecha/hora actual inyectada).
   - **Salida:** `{ badgeLabel, semanticStatus: 'healthy' | 'warning' | 'neutral', daysSinceLastSync, isSessionDayCurrent }`.
   - **Regla:** Calcula la diferencia exacta entre `hoy` y `lastSyncIso`. Si el dispositivo está en `offline_local_ready`, retorna `"Offline · Respaldo Local Activo"` sin error; si han pasado más de 24h respecto a `hoy`, añade recordatorio discreto de sincronización en el perfil.

3. **`buildBottomNavTabsMap(activeTabIndex, pendingAlertsByTab, hoy)`** — *(Cubre `RF-01.4`)*
   - **Entrada:** `activeTabIndex` (`0..3`), `pendingAlertsByTab` (mapa de badges opcionales), `hoy`.
   - **Salida:** Lista/Mapa ordenado e inmutable de 4 descriptores:
     - `0 -> { id: 'scanner', label: 'Escáner', iconKey: 'foliar_frame_vector', isSelected }`
     - `1 -> { id: 'history', label: 'Historial', iconKey: 'history_clock_vector', isSelected }`
     - `2 -> { id: 'aiAgent', label: 'Agente IA', iconKey: 'brixy_spark_vector', isSelected }`
     - `3 -> { id: 'irrigation', label: 'Riego', iconKey: 'water_drop_vector', isSelected }`
   - **Regla:** Garantiza que jamás existan emojis en `label` ni en `iconKey`, y que cualquier índice fuera de `0..3` se normalice a `0` (`Escáner`).

4. **`computeTabTransitionEffects(previousTabIndex, nextTabIndex, isDrawerOpen, hoy)`** — *(Cubre `RF-01.5`)*
   - **Entrada:** `previousTabIndex`, `nextTabIndex`, `isDrawerOpen`, `hoy`.
   - **Salida:** `{ shouldPauseCameraStream: bool, shouldResumeCameraStream: bool, targetTabIndex: int, transitionAtIso: hoy }`.
   - **Regla:** Si `nextTabIndex != 0` o `isDrawerOpen == true`, fuerza `shouldPauseCameraStream = true` para cumplir con el Artículo IV.1 de ahorro de batería/RAM en celulares antiguos.

---

## 3. Algoritmo del Mapa en Pseudocódigo

Este algoritmo construye el **Mapa de Estado Global de Navegación y Tema (`ShellLayoutStateMap`)** que alimenta la barra superior y las 4 pestañas inferiores sin lógica dentro de la vista *(Cubre `RF-01.1`, `RF-01.2`, `RF-01.3`, `RF-01.4`, `RF-01.5`)*:

```text
ALGORITMO ConstruirMapaEstadoAppShell(preferencesDto, isDrawerOpen, pendingDictamenId, hoy)
  ENTRADA:
    preferencesDto: Objeto con { themeMode, activeTabIndex, connectionStatus, operatorProfile, lastSyncIso }
    isDrawerOpen: Booleano que indica si el panel lateral (HU-02) está desplegado
    pendingDictamenId: String opcional cuando HU-03 termina un escaneo y redirige a HU-04
    hoy: Timestamp ISO-8601 del instante actual ("2026-11-28T12:00:00-04:00")

  SALIDA:
    mapaShell: Mapa estructurado e inmutable para renderizar CepalTopAppBar y CepalBottomNavBar

  INICIO
    // 1. Resolver redirección automática desde Escáner (HU-03 -> HU-04 en pestaña Historial) [RF-01.5]
    SI pendingDictamenId != NULO Y pendingDictamenId != "" ENTONCES
      indiceActivo <- 1 // Pestaña "Historial"
      subVistaHistorial <- "DICTAMEN_DETAIL"
    SINO
      indiceActivo <- LimitarRango(preferencesDto.activeTabIndex, 0, 3)
      subVistaHistorial <- "HISTORY_LIST"
    FIN SI

    // 2. Construir Mapa de Tokens Visuales del Tema (Sol vs Bodega) [RF-01.2]
    esModoOscuro <- (preferencesDto.themeMode == "dark_cellar_low_glare")
    mapaTema <- CREAR_MAPA(
      "mode": preferencesDto.themeMode,
      "canvasBg": esModoOscuro ? "#0D1612" : "#F8FAF6",
      "barSurfaceBg": esModoOscuro ? "#14221C" : "#FFFFFF",
      "primaryText": esModoOscuro ? "#ECFDF3" : "#0F291E",
      "accentColor": esModoOscuro ? "#4ADE80" : "#1B6B3A",
      "borderColor": esModoOscuro ? "#23392F" : "#D0DCD5",
      "toggleButtonIconKey": esModoOscuro ? "sun_vector" : "moon_vector",
      "toggleButtonA11yLabel": esModoOscuro ? "Cambiar a modo claro para sol" : "Cambiar a modo oscuro para bodega"
    )

    // 3. Evaluar estado del operador y conexión respecto a "hoy" [RF-01.1, RF-01.3]
    horasDesdeSync <- DiferenciaEnHoras(hoy, preferencesDto.lastSyncIso)
    mapaCabecera <- CREAR_MAPA(
      "leftDrawerButton": { "iconKey": "menu_lines_vector", "minTouchDp": 48, "isOpen": isDrawerOpen },
      "centerBrand": { "title": "Cepal", "logoVectorKey": "cepal_vine_leaf_vector" },
      "rightThemeButton": { "iconKey": mapaTema["toggleButtonIconKey"], "minTouchDp": 48 },
      "rightProfileButton": {
        "iconKey": "operator_user_vector",
        "minTouchDp": 48,
        "operatorName": preferencesDto.operatorProfile.displayName,
        "connectionBadge": preferencesDto.connectionStatus == "offline_local_ready" ? "OFFLINE_READY" : "ONLINE",
        "syncStaleWarning": (horasDesdeSync >= 24)
      }
    )

    // 4. Construir Mapa Indexado de las 4 Pestañas Inferiores [RF-01.4, RF-01.5]
    definicionPestanas <- [
      { "index": 0, "id": "scanner",    "label": "Escáner",   "iconKey": "scanner_viewfinder_vector" },
      { "index": 1, "id": "history",    "label": "Historial", "iconKey": "history_records_vector" },
      { "index": 2, "id": "aiAgent",    "label": "Agente IA", "iconKey": "brixy_assistant_vector" },
      { "index": 3, "id": "irrigation", "label": "Riego",     "iconKey": "irrigation_drop_vector" }
    ]

    mapaPestanas <- MAPA_VACIO()
    PARA CADA item EN definicionPestanas HACER
      seleccionada <- (item.index == indiceActivo)
      mapaPestanas[item.index] <- CREAR_MAPA(
        "id": item.id,
        "label": item.label,
        "iconKey": item.iconKey,
        "isSelected": seleccionada,
        "fgColor": seleccionada ? mapaTema["accentColor"] : mapaTema["primaryText"],
        "minTouchDp": 48
      )
    FIN PARA

    // 5. Determinar política de ahorro de recursos de cámara [RF-01.5]
    pausarCamara <- (indiceActivo != 0) O (isDrawerOpen == VERDADERO)

    RETORNAR CREAR_MAPA(
      "evaluatedAtIso": hoy,
      "activeTabIndex": indiceActivo,
      "historySubView": subVistaHistorial,
      "pendingDictamenId": pendingDictamenId,
      "shouldPauseCameraStream": pausarCamara,
      "theme": mapaTema,
      "topBar": mapaCabecera,
      "bottomTabs": mapaPestanas
    )
  FIN
```

---

## 4. Cómo se Pinta en la Interfaz (Renderizado Flutter UI)

1. **Lienzo Raíz (`CepalAppShellScreen`) — *(Cubre `RF-01.1`, `RF-01.5`)*:**
   - Se envuelve en un `ValueListenableBuilder<ShellLayoutStateMap>` conectado a `AppShellController`.
   - Usa un `Scaffold` con `backgroundColor` tomado directamente de `mapaShell.theme.canvasBg` (`#F8FAF6` en modo sol, `#0D1612` en modo bodega).
   - No emplea opacidades translúcidas ni `extendBody: true` (evita overdraw y `BackdropFilter` en GPUs antiguas, cumpliendo el Artículo IV.1).
2. **Pintado de la Barra Superior (`CepalTopAppBar`) — *(Cubre `RF-01.1`, `RF-01.2`, `RF-01.3`)*:**
   - Implementa `PreferredSizeWidget` con `Size.fromHeight(56.0)` y borde inferior sólido de `1.0 dp` (`Border(bottom: BorderSide(color: borderColor, width: 1))`).
   - **Izquierda:** `SizedBox(width: 48, height: 48)` con `IconButton` que invoca `Scaffold.of(context).openDrawer()` y notifica `onDrawerOpened` para pausar el sensor de cámara.
   - **Centro:** `Row(mainAxisSize: MainAxisSize.min)` centrado con `CustomPaint(size: Size(22, 22), painter: CepalVineLeafVectorPainter())` + `SizedBox(width: 8)` + `Text('Cepal', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18))`.
   - **Derecha:** Dos botones de `48x48 dp`:
     - Botón de tema: Pinta el vector lineal `SunVectorPainter` o `MoonVectorPainter` según `mapaShell.topBar.rightThemeButton.iconKey`. Al pulsarlo llama a `controller.toggleThemeMode(hoy)`.
     - Botón de perfil: Pinta `OperatorUserVectorPainter` con un punto semafórico sólido de `8x8 dp` (Verde `#1E7A4C` = listo local / en línea) en la esquina superior derecha.
3. **Pintado del Cuerpo Central (`IndexedStack`) — *(Cubre `RF-01.4`, `RF-01.5`)*:**
   - Mantiene las 4 vistas principales montadas de forma ligera, pasando `isCameraActive: !mapaShell.shouldPauseCameraStream` al `FoliarScannerScreen` (`HU-03`) y `activeDictamenId: mapaShell.pendingDictamenId` al flujo de `Historial` (`HU-04` / `HU-05`).
4. **Pintado de la Barra Inferior (`CepalBottomNavBar`) — *(Cubre `RF-01.4`)*:**
   - `SafeArea(top: false)` conteniendo un `Container` de altura `64.0 dp` con fondo sólido `barSurfaceBg` y borde superior sólido `1.0 dp`.
   - `Row` con 4 hijos `Expanded`. Cada ítem es un `InkWell` con `ConstrainedBox(constraints: BoxConstraints(minHeight: 48, minWidth: 48))`, columna con el icono vectorial lineal (`24x24 dp`), espacio de `4 dp` y etiqueta `Text` (`12 sp`, `FontWeight.w600` cuando está activo) en el orden estricto: **Escáner**, **Historial**, **Agente IA**, **Riego**.

---

## 5. Decisiones Técnicas Justificadas (y Alternativa Descartada)

| # | Decisión Técnica Elegida | Justificación (Constitución y Campo) | Alternativa Descartada y Por Qué | RF Cubiertos |
| :--- | :--- | :--- | :--- | :--- |
| **DT-01.1** | **Barras opacas con borde sólido `1px` en lugar de barras translúcidas** | En celulares antiguos (Gama baja Android), las superficies opacas evitan el *overdraw* y garantizan un contraste superior a `12:1` bajo luz solar directa (Art. IV.1 y Art. V.2). | **Alternativa descartada:** `BackdropFilter` (efecto glassmorphism / desenfoque en barra inferior y cabecera). Descartada por prohibición expresa del Artículo IV.1 y caída severa de FPS. | `RF-01.1`, `RF-01.2` |
| **DT-01.2** | **Vectores lineales con `CustomPainter` / Paths constantes (`const`)** | Cero peso adicional de fuentes de iconos externas o assets PNG; escalado nítido y cumplimiento estricto de cero emojis. | **Alternativa descartada:** Usar emojis Unicode (`🌿`, `🌙`, `💧`) o paquetes pesados de iconos externos. Descartada porque el PDF de HU-01 prohíbe emojis y la Constitución Art. VI.2 exige minimalismo de dependencias. | `RF-01.1`, `RF-01.4` |
| **DT-01.3** | **`IndexedStack` controlado con señal explícita `shouldPauseCameraStream`** | Conserva el scroll de Historial, Chat Brixy y Riego al cambiar de pestaña (< 16ms de latencia), pero detiene inmediatamente el preview de cámara cuando el índice no es `0`. | **Alternativa descartada:** `Navigator.pushReplacement` en cada toque de pestaña (destruye el estado del chat/filtros) o `IndexedStack` sin pausa de cámara (drena batería y calienta celulares antiguos). | `RF-01.4`, `RF-01.5` |
| **DT-01.4** | **`ValueNotifier<ShellLayoutStateMap>` nativo de Flutter** | Forma parte del SDK estándar, no requiere generación de código ni paquetes de terceros y reconstruye únicamente los widgets suscritos. | **Alternativa descartada:** Redux / Bloc con múltiples paquetes de codegen (`build_runner`, `freezed`). Descartada por el Artículo VI.2 (minimalismo en `pubspec.yaml`). | `RF-01.2`, `RF-01.5` |

---

## 6. Estrategia de Tests (`node --test` + `flutter test`)

Para garantizar una verificación ultrarrápida y determinista de las funciones puras y del algoritmo del mapa antes y durante la construcción de los widgets:

### 6.1. Validación de Contratos y Lógica Pura con `node --test`
- **Archivo ejecutable:** `apps/mobile/specs/spec-001-cabecera-navegacion-modo-oscuro/contracts/shell_logic.test.mjs`
- **Comando:** `node --test "e:\cepal ai sdd\cepal-ai\apps\mobile\specs\spec-001-cabecera-navegacion-modo-oscuro\contracts\shell_logic.test.mjs"`
- **Casos de prueba cubiertos:**
  1. **[Test `RF-01.2`]** `resolveNextThemeMode` con parámetro fijo `hoy = "2026-11-28T12:00:00-04:00"` alterna bidireccionalmente entre `light_field_high_contrast` (icono `moon_vector`) y `dark_cellar_low_glare` (icono `sun_vector`).
  2. **[Test `RF-01.3`]** `evaluateOperatorConnectionBadge` calcula correctamente la antigüedad de sincronización usando `hoy` sin depender del reloj del sistema.
  3. **[Test `RF-01.4`]** `buildBottomNavTabsMap` devuelve exactamente 4 pestañas en el orden `[Escáner, Historial, Agente IA, Riego]` y valida mediante expresión regular que ningún `label` ni `iconKey` contenga caracteres emoji Unicode.
  4. **[Test `RF-01.5`]** `ConstruirMapaEstadoAppShell` activa `shouldPauseCameraStream = true` cuando el usuario pasa a `Historial` (`1`), `Agente IA` (`2`), `Riego` (`3`) o abre el Drawer, y redirige automáticamente al índice `1` cuando recibe un `pendingDictamenId`.

### 6.2. Pruebas de Widgets en Flutter (`flutter test`)
- **Archivo:** `apps/mobile/test/ui/shell/app_shell_test.dart`
- Verifica en el árbol de widgets el tamaño táctil mínimo (`>= 48x48 dp`), la presencia del título `"Cepal"`, el cambio de tema al pulsar el botón Sol/Luna y la navegación por las 4 pestañas.
