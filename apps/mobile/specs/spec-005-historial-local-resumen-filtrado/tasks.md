# TASKS-005: Desglose de Tareas — Listado de Historial Local, Resumen Sanitario y Filtrado (HU-05)

- **Especificación:** `apps/mobile/specs/spec-005-historial-local-resumen-filtrado/spec.md`
- **Plan Técnico:** `apps/mobile/specs/spec-005-historial-local-resumen-filtrado/plan.md`
- **Estimación por tarea:** 20–30 minutos máximo (en orden estricto de dependencia).

---

## Fase 1: Dominio, Contratos y Lógica Pura

- [ ] **T-05.1 — Definir entidades `SanitaryDistribution`, `HistoryFilterCategory` y `SavedDictamenSummary`** *(Est: 20 min)*
  - **Archivos:** `apps/mobile/lib/domain/history/sanitary_distribution.dart`, `apps/mobile/lib/domain/history/saved_dictamen_summary.dart`
  - **RF que cubre:** `RF-05.1`, `RF-05.3`, `RF-05.4`
  - **Descripción:** Modelar la distribución porcentual (`Sana`, `Alerta`, `Crítico`), las 5 categorías de filtro (`Todas`, `Mildiu`, `Oídio`, `Botrytis`, `Hoja Sana`) y el resumen de tarjeta de historial cumpliendo `SanitaryHistoryOverviewDto`.
  - **Hecho cuando:** Las clases son inmutables, no dependen de paquetes de UI y compilan con 0 warnings.

- [ ] **T-05.2 — Implementar funciones puras de resumen sanitario, filtrado y algoritmo del mapa con parámetro `"hoy"`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/domain/history/history_pure_logic.dart`
  - **RF que cubre:** `RF-05.1`, `RF-05.2`, `RF-05.3`, `RF-05.4`, `RF-05.5`
  - **Descripción:** Implementar `computeSanitaryDistribution(savedRecords, hoy)`, `filterAndSortHistoryRecords(savedRecords, categoryFilter, searchQuery, hoy)`, `buildCategoryChipsMap(...)` y `buildHistoryOverviewStateMap(...)`.
  - **Hecho cuando:** El cálculo porcentual suma exactamente `100%` (o `0%` si no hay registros), el buscador es insensible a tildes/mayúsculas (`"oidio"` encuentra `"Oídio"`) y las fechas se formatean respecto a `hoy`.

- [ ] **T-05.3 — Crear contrato ejecutable y suite `node --test` para el Historial Local** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/specs/spec-005-historial-local-resumen-filtrado/contracts/history_logic_contract.mjs`, `apps/mobile/specs/spec-005-historial-local-resumen-filtrado/contracts/history_logic.test.mjs`
  - **RF que cubre:** `RF-05.1` a `RF-05.5`
  - **Descripción:** Implementar los tests de contrato de `PLAN-005 §6.1` validando la barra segmentada (`Sana`, `Alerta`, `Crítico`), los 5 chips de filtro, la búsqueda combinada por cuartel/lote/patógeno y la selección de un registro para `Ver Dictamen`.
  - **Hecho cuando:** `node --test "e:\cepal ai sdd\cepal-ai\apps\mobile\specs\spec-005-historial-local-resumen-filtrado\contracts\history_logic.test.mjs"` pasa con `0 fail`.

---

## Fase 2: Datos Mock Precargados y Controlador de Historial

- [ ] **T-05.4 — Precargar muestras vitícolas realistas en `MockLocalDictamenRepository` e implementar `HistoryListController`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/data/dictamen/mock_local_dictamen_repository.dart`, `apps/mobile/lib/controllers/history/history_list_controller.dart`
  - **RF que cubre:** `RF-05.1`, `RF-05.2`, `RF-05.3`, `RF-05.4`, `RF-05.5`
  - **Descripción:** Precargar registros representativos de *Mildiu*, *Oídio*, *Botrytis* y *Hoja Sana* en distintos cuarteles y lotes, y conectar `HistoryListController` para gestionar búsqueda, selección de chips, apertura de `Ver Dictamen` (`HU-04`) y liberación del `TextEditingController` en `dispose()`.
  - **Hecho cuando:** Al guardar un nuevo dictamen desde `HU-04`, el contador total y la distribución porcentual de `HistoryListController` se actualizan de forma reactiva e inmediata.

---

## Fase 3: Construcción de Componentes UI del Historial

- [ ] **T-05.5 — Construir `SanitarySummaryCardWidget` (Contador total y barra segmentada)** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/history/sanitary_summary_card_widget.dart`
  - **RF que cubre:** `RF-05.1`
  - **Descripción:** Pintar el contador total de registros guardados en el dispositivo y la barra horizontal segmentada de distribución porcentual (`Sana`, `Alerta`, `Crítico`) con colores semafóricos de alto contraste e iconos vectoriales.
  - **Hecho cuando:** La barra segmentada refleja visualmente los porcentajes de `Sana`, `Alerta` y `Crítico` usando widgets nativos (`Row`/`Flexible`) sin librerías externas de charts.

- [ ] **T-05.6 — Construir `HistorySearchAndFiltersBar` (Buscador y 5 chips horizontales)** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/history/history_search_and_filters_bar.dart`
  - **RF que cubre:** `RF-05.2`, `RF-05.3`
  - **Descripción:** Construir el campo de búsqueda por cuartel, lote o patógeno con botón para limpiar, y la fila horizontal de filtros en el orden exacto: `Todas`, `Mildiu`, `Oídio`, `Botrytis`, `Hoja Sana` (`minHeight: 48 dp`).
  - **Hecho cuando:** Al escribir en el buscador o tocar cualquiera de los 5 chips, se invoca el callback de filtrado en tiempo real.

- [ ] **T-05.7 — Construir `SavedDictamenListCard` y ensamblar `HistoryScreen` con transición a `DictamenReportView`** *(Est: 30 min)*
  - **Archivos:** `apps/mobile/lib/ui/history/saved_dictamen_list_card.dart`, `apps/mobile/lib/ui/history/history_screen.dart`
  - **RF que cubre:** `RF-05.4`, `RF-05.5`
  - **Descripción:** Crear la tarjeta de registro con miniatura (`cacheWidth: 128, cacheHeight: 128`), cuartel y lote, fecha/hora, diagnóstico, porcentaje de confianza, etiqueta de riesgo y botón `Ver Dictamen`, renderizadas en un `ListView.builder` dentro de `HistoryScreen`.
  - **Hecho cuando:** Al pulsar `Ver Dictamen` en cualquier tarjeta (o al llegar redirigido desde el Escáner `HU-03`), `HistoryScreen` muestra el `DictamenReportView` (`HU-04`) y al pulsar retroceso regresa al listado conservando los filtros activos.

---

## Fase 4: Verificación y Pruebas de Widgets

- [ ] **T-05.8 — Escribir y ejecutar Widget Tests de `SPEC-005`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/test/ui/history/history_screen_test.dart`
  - **RF que cubre:** `RF-05.1` a `RF-05.5`
  - **Descripción:** Verificar mediante `flutter test` la tarjeta resumen con su barra porcentual, el filtrado con los 5 chips (`Todas`, `Mildiu`, `Oídio`, `Botrytis`, `Hoja Sana`), la búsqueda por texto de lote/cuartel y la navegación al pulsar `Ver Dictamen`.
  - **Hecho cuando:** `flutter test test/ui/history/history_screen_test.dart` y `flutter analyze` pasan al 100% sin errores ni warnings.
