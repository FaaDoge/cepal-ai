# TASKS-002: Desglose de Tareas — Panel Lateral de Referencia, Diagnóstico Offline y Soporte (HU-02)

- **Especificación:** `apps/mobile/specs/spec-002-panel-lateral-referencia-soporte/spec.md`
- **Plan Técnico:** `apps/mobile/specs/spec-002-panel-lateral-referencia-soporte/plan.md`
- **Estimación por tarea:** 20–30 minutos máximo (en orden estricto de dependencia).

---

## Fase 1: Dominio, Contratos y Lógica Pura

- [ ] **T-02.1 — Modelar entidades `DiseaseCatalogEntry`, `CaptureGuideline` y `OfflineSystemStatus`** *(Est: 20 min)*
  - **Archivos:** `apps/mobile/lib/domain/drawer/disease_catalog_entry.dart`, `apps/mobile/lib/domain/drawer/offline_system_status.dart`
  - **RF que cubre:** `RF-02.1`, `RF-02.2`, `RF-02.3`, `RF-02.4`, `RF-02.5`
  - **Descripción:** Definir las estructuras de datos inmutables para las 4 fichas del catálogo fitosanitario (*Mildiu*, *Oídio*, *Botrytis*, *Hoja Sana*), las 3 recomendaciones de captura y el estado de almacenamiento/modelo local.
  - **Hecho cuando:** Las entidades compilan en Dart puro sin dependencias de UI y soportan serialización desde/hacia el esquema `OfflineDiagnosticsAndCatalogDto`.

- [ ] **T-02.2 — Implementar funciones puras del Drawer y algoritmo del mapa con parámetro `"hoy"`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/domain/drawer/drawer_pure_logic.dart`
  - **RF que cubre:** `RF-02.1`, `RF-02.2`, `RF-02.3`, `RF-02.4`, `RF-02.5`
  - **Descripción:** Implementar `computeCacheClearTransition(currentStatusDto, hoy)`, `evaluateOfflineReadinessStatus(diagnosticsDto, hasNetworkSignal, hoy)`, `validateAndMaskApiKey(rawInput, hoy)`, `buildPathologyCatalogMap(...)` y `buildReferenceDrawerStateMap(...)`.
  - **Hecho cuando:** `computeCacheClearTransition` pone `tempCacheSizeBytes` en `0` manteniendo intacto `savedReportsCount`, y `validateAndMaskApiKey` oculta la clave devolviendo solo los últimos 4 caracteres con timestamp `hoy`.

- [ ] **T-02.3 — Crear contrato ejecutable y suite `node --test` para el Panel Lateral** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/specs/spec-002-panel-lateral-referencia-soporte/contracts/drawer_logic_contract.mjs`, `apps/mobile/specs/spec-002-panel-lateral-referencia-soporte/contracts/drawer_logic.test.mjs`
  - **RF que cubre:** `RF-02.1` a `RF-02.5`
  - **Descripción:** Implementar los tests de contrato de `PLAN-002 §6.1` verificando las 4 patologías, preservación de informes guardados al limpiar caché temporal, las 3 guías vectoriales y el enmascaramiento de API Key con parámetro `hoy`.
  - **Hecho cuando:** `node --test "e:\cepal ai sdd\cepal-ai\apps\mobile\specs\spec-002-panel-lateral-referencia-soporte\contracts\drawer_logic.test.mjs"` pasa con `0 fail`.

---

## Fase 2: Datos Mock y Controlador del Drawer

- [ ] **T-02.4 — Implementar `SystemReferenceRepository` y `MockSystemReferenceRepository`** *(Est: 20 min)*
  - **Archivos:** `apps/mobile/lib/domain/drawer/system_reference_repository.dart`, `apps/mobile/lib/data/drawer/mock_system_reference_repository.dart`
  - **RF que cubre:** `RF-02.1` a `RF-02.5`
  - **Descripción:** Cargar en el Mock las fichas clínicas completas de *Mildiu* (`Plasmopara viticola`), *Oídio* (`Erysiphe necator`), *Botrytis* (`Botrytis cinerea`) y *Hoja Sana*, junto con las 3 guías de captura y el estado `Modelo local foliar: Activo offline`.
  - **Hecho cuando:** El repositorio Mock responde en modo 100% offline con todos los campos requeridos por `OfflineDiagnosticsAndCatalogDto`.

- [ ] **T-02.5 — Implementar `ReferenceDrawerController` con limpieza de caché en RAM** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/controllers/drawer/reference_drawer_controller.dart`
  - **RF que cubre:** `RF-02.1`, `RF-02.2`, `RF-02.3`, `RF-02.5`
  - **Descripción:** Gestionar los estados `DrawerLoading`, `DrawerLoaded`, `ClearingTempCache`, `CacheClearedSuccess`, `CatalogExpanded` y `ApiConfigSaving`, invocando `PaintingBinding.instance.imageCache.clear()` al liberar caché temporal.
  - **Hecho cuando:** Al ejecutar `clearTemporaryCache(hoy)`, el controlador emite `CacheClearedSuccess` con `0 MB` temporales, conserva el conteo de informes guardados y libera sus recursos en `dispose()`.

---

## Fase 3: Construcción de Secciones UI del Panel Lateral

- [ ] **T-02.6 — Construir `CatalogSectionWidget` (Catálogo de Enfermedades y Hoja Sana)** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/drawer/catalog_section_widget.dart`
  - **RF que cubre:** `RF-02.1`
  - **Descripción:** Crear la vista/acordeón desplegable del *Catálogo de Enfermedades* con tarjetas de alto contraste para Mildiu, Oídio, Botrytis y Hoja Sana (síntomas en haz y envés + iconos vectoriales) y botón de retorno.
  - **Hecho cuando:** El usuario puede abrir el catálogo, inspeccionar los síntomas clave de las 4 fichas y pulsar el botón de retorno sin cargar imágenes RAW pesadas.

- [ ] **T-02.7 — Construir `OfflineDiagnosticsCardWidget` y `FieldCaptureGuideWidget`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/drawer/offline_diagnostics_card_widget.dart`, `apps/mobile/lib/ui/drawer/field_capture_guide_widget.dart`
  - **RF que cubre:** `RF-02.2`, `RF-02.3`, `RF-02.4`
  - **Descripción:** Pintar los indicadores `Modelo local foliar (Activo offline)`, estado de `Conexión Brixy IA`, contador de informes guardados, botón `Liberar caché temporal` (`minHeight: 48 dp`) y las 3 recomendaciones ilustradas con iconos vectoriales (luz sin sombras duras, encuadre 15–20 cm, enfoque con revisión del envés).
  - **Hecho cuando:** Ambos widgets se renderizan con constructores `const` donde aplica, sin emojis, y el botón de caché dispara el callback de limpieza mostrando los MB liberados.

- [ ] **T-02.8 — Construir `SupportAndApiConfigWidget` y ensamblar `CepalReferenceDrawer`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/drawer/support_and_api_config_widget.dart`, `apps/mobile/lib/ui/drawer/cepal_reference_drawer.dart`
  - **RF que cubre:** `RF-02.1`, `RF-02.5`
  - **Descripción:** Crear el botón `Contactar soporte agronómico`, la sección desplegable para `Clave de API / Asistente en línea` con `obscureText: true` y liberación de `TextEditingController` en `dispose()`, e integrar las 4 secciones en `CepalReferenceDrawer`.
  - **Hecho cuando:** El panel lateral completo se abre desde `CepalAppShellScreen` (`HU-01`), muestra sus 4 bloques y cierra el teclado limpiamente al plegarse.

---

## Fase 4: Verificación y Pruebas de Widgets

- [ ] **T-02.9 — Escribir y ejecutar Widget Tests de `SPEC-002`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/test/ui/drawer/reference_drawer_test.dart`
  - **RF que cubre:** `RF-02.1` a `RF-02.5`
  - **Descripción:** Verificar mediante `flutter test` la visualización del catálogo de patologías, los indicadores offline, la reducción a `0 MB` al pulsar `Liberar caché temporal` sin alterar los informes guardados, las 3 guías de captura y la sección de soporte/API.
  - **Hecho cuando:** `flutter test test/ui/drawer/reference_drawer_test.dart` y `flutter analyze` finalizan con 0 errores y 0 warnings.
