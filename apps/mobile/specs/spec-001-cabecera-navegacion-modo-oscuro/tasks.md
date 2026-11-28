# TASKS-001: Desglose de Tareas — Cabecera Global, Modo Oscuro y Barra de Navegación Inferior (HU-01)

- **Especificación:** `apps/mobile/specs/spec-001-cabecera-navegacion-modo-oscuro/spec.md`
- **Plan Técnico:** `apps/mobile/specs/spec-001-cabecera-navegacion-modo-oscuro/plan.md`
- **Estimación por tarea:** 20–30 minutos máximo (en orden estricto de dependencia).

---

## Fase 1: Dominio, Contratos y Lógica Pura (Sin dependencias de UI)

- [x] **T-01.1 — Definir enum `CepalMainTab` y entidad `AppShellPreferences`** *(Est: 20 min)*
  - **Archivos:** `apps/mobile/lib/domain/shell/cepal_main_tab.dart`, `apps/mobile/lib/domain/shell/app_shell_preferences.dart`
  - **RF que cubre:** `RF-01.2`, `RF-01.3`, `RF-01.4`
  - **Descripción:** Modelar las 4 pestañas inmutables en orden exacto (`0: Escáner`, `1: Historial`, `2: Agente IA`, `3: Riego`) y el DTO `AppShellPreferences` sin importar `flutter/material.dart` (Constitución Art. III.1).
  - **Hecho cuando:** `flutter analyze` pasa con 0 warnings y una aserción verifica que `CepalMainTab.values.map((t) => t.label)` coincide exactamente con `['Escáner', 'Historial', 'Agente IA', 'Riego']` sin emojis.

- [x] **T-01.2 — Implementar funciones puras de lógica y algoritmo del mapa con parámetro `"hoy"`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/domain/shell/shell_pure_logic.dart`
  - **RF que cubre:** `RF-01.1`, `RF-01.2`, `RF-01.3`, `RF-01.4`, `RF-01.5`
  - **Descripción:** Implementar `resolveNextThemeMode(currentThemeMode, hoy)`, `evaluateOperatorConnectionBadge(preferencesDto, hoy)`, `buildBottomNavTabsMap(activeTabIndex, pendingAlertsByTab, hoy)`, `computeTabTransitionEffects(previousTabIndex, nextTabIndex, isDrawerOpen, hoy)` y `buildAppShellStateMap(...)`.
  - **Hecho cuando:** Todas las funciones son puras (cero llamadas internas a `DateTime.now()`), reciben `hoy` por parámetro y devuelven mapas inmutables con `shouldPauseCameraStream = true` siempre que `activeTabIndex != 0` o `isDrawerOpen == true`.

- [x] **T-01.3 — Crear contrato ejecutable y suite `node --test` de lógica del App Shell** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/specs/spec-001-cabecera-navegacion-modo-oscuro/contracts/shell_logic_contract.mjs`, `apps/mobile/specs/spec-001-cabecera-navegacion-modo-oscuro/contracts/shell_logic.test.mjs`
  - **RF que cubre:** `RF-01.1`, `RF-01.2`, `RF-01.3`, `RF-01.4`, `RF-01.5`
  - **Descripción:** Codificar las pruebas de contrato de `PLAN-001 §6.1` validando alternancia Sol/Luna, vigencia respecto a `hoy`, orden de las 4 pestañas sin emojis y redirección automática a Historial cuando existe `pendingDictamenId`.
  - **Hecho cuando:** El comando `node --test "e:\cepal ai sdd\cepal-ai\apps\mobile\specs\spec-001-cabecera-navegacion-modo-oscuro\contracts\shell_logic.test.mjs"` finaliza con 100% de tests en verde (`0 fail`).

---

## Fase 2: Datos Mock y Controlador de Estado

- [x] **T-01.4 — Implementar interfaz `ShellPreferencesRepository` y `MockShellPreferencesRepository`** *(Est: 20 min)*
  - **Archivos:** `apps/mobile/lib/domain/shell/shell_preferences_repository.dart`, `apps/mobile/lib/data/shell/mock_shell_preferences_repository.dart`
  - **RF que cubre:** `RF-01.2`, `RF-01.3`
  - **Descripción:** Crear el repositorio abstracto y su implementación Mock en memoria con persistencia local simulada para tema claro/oscuro y estado `offline_local_ready` (Constitución Art. II.3).
  - **Hecho cuando:** El repositorio Mock devuelve preferencias iniciales válidas en `< 5 ms` y persiste los cambios de `themeMode` entre lecturas sucesivas.

- [x] **T-01.5 — Implementar `AppShellController` con gestión de estados y redirección a Dictamen** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/controllers/shell/app_shell_controller.dart`
  - **RF que cubre:** `RF-01.2`, `RF-01.4`, `RF-01.5`
  - **Descripción:** Orquestar `ShellInitial`, `ShellReady`, `DrawerOpen` y `ThemeSwitching` mediante `ValueNotifier`, exponiendo `toggleThemeMode(hoy)`, `selectTab(tab, hoy)` y `redirectToHistoryWithDictamen(dictamenId, hoy)`.
  - **Hecho cuando:** Al invocar `redirectToHistoryWithDictamen('DIC-01', hoy)`, el controlador cambia `activeTabIndex` a `1` (`Historial`), fija `shouldPauseCameraStream = true` y libera sus listeners correctamente en `dispose()`.

---

## Fase 3: Tokens de Tema, Iconografía Vectorial y Componentes UI

- [x] **T-01.6 — Definir tokens de tema WCAG AAA (`CepalThemeTokens`) e iconografía vectorial lineal (`CepalVectorIcons`)** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/theme/cepal_theme_tokens.dart`, `apps/mobile/lib/ui/shell/cepal_vector_icons.dart`
  - **RF que cubre:** `RF-01.1`, `RF-01.2`, `RF-01.4`
  - **Descripción:** Configurar paletas de Modo Claro Solar (`#F8FAF6` / `#0F291E`) y Modo Oscuro Bodega (`#0D1612` / `#ECFDF3`) con bordes sólidos `1px` (cero `BackdropFilter`) y trazos vectoriales lineales para marca Cepal, Luna, Sol, Perfil y las 4 pestañas.
  - **Hecho cuando:** Todos los contrastes texto/fondo superan `7:1` (WCAG AAA) y no existe ningún emoji ni `BackdropFilter` en los archivos de `ui/`.

- [x] **T-01.7 — Construir widget `CepalTopAppBar` (Cabecera Global Fija)** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/shell/cepal_top_app_bar.dart`
  - **RF que cubre:** `RF-01.1`, `RF-01.2`, `RF-01.3`
  - **Descripción:** Crear barra superior fija (`56 dp`) con constructores `const`, botón izquierdo de menú lateral (`48x48 dp`), marca central **Cepal** con icono vectorial, botón derecho de Modo Oscuro (Luna/Sol `48x48 dp`) y botón de perfil/estado (`48x48 dp`).
  - **Hecho cuando:** El widget renderiza los 4 elementos en sus posiciones exactas con áreas táctiles verificables de al menos `48x48 dp` y emite callbacks puros sin contener lógica de negocio.

- [x] **T-01.8 — Construir widget `CepalBottomNavBar` y ensamblar `CepalAppShellScreen`** *(Est: 30 min)*
  - **Archivos:** `apps/mobile/lib/ui/shell/cepal_bottom_nav_bar.dart`, `apps/mobile/lib/ui/shell/cepal_app_shell_screen.dart`
  - **RF que cubre:** `RF-01.1`, `RF-01.4`, `RF-01.5`
  - **Descripción:** Construir la barra de navegación inferior con las 4 pestañas exactas (`Escáner`, `Historial`, `Agente IA`, `Riego`) e integrarla en `CepalAppShellScreen` junto a `CepalTopAppBar`, `drawer` (`HU-02`) e `IndexedStack`.
  - **Hecho cuando:** Se puede navegar entre las 4 pestañas y alternar el tema claro/oscuro sin perder el estado de la pestaña activa.

---

## Fase 4: Verificación y Pruebas de Widgets

- [x] **T-01.9 — Escribir y ejecutar Widget Tests de `SPEC-001`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/test/ui/shell/app_shell_test.dart`
  - **RF que cubre:** `RF-01.1`, `RF-01.2`, `RF-01.3`, `RF-01.4`, `RF-01.5`
  - **Descripción:** Verificar mediante `flutter test` los criterios `CA-01` a `CA-05` (cabecera fija, cambio de icono Sol/Luna y tema, orden exacto de las 4 pestañas sin emojis y redirección programática a Historial).
  - **Hecho cuando:** `flutter test test/ui/shell/app_shell_test.dart` y `flutter analyze` pasan al 100% sin errores ni warnings.
