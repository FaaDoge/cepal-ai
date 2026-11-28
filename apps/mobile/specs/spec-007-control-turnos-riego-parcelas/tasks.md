# TASKS-007: Desglose de Tareas — Registro y Control de Turnos de Riego por Parcelas (HU-07)

- **Especificación:** `apps/mobile/specs/spec-007-control-turnos-riego-parcelas/spec.md`
- **Plan Técnico:** `apps/mobile/specs/spec-007-control-turnos-riego-parcelas/plan.md`
- **Estimación por tarea:** 20–30 minutos máximo (en orden estricto de dependencia).

---

## Fase 1: Dominio, Contratos y Lógica Pura

- [ ] **T-07.1 — Definir entidades `ParcelIrrigationUnit`, `IrrigationOverview` y `IrrigationShiftStatus`** *(Est: 20 min)*
  - **Archivos:** `apps/mobile/lib/domain/irrigation/parcel_irrigation_unit.dart`
  - **RF que cubre:** `RF-07.1`, `RF-07.2`
  - **Descripción:** Modelar cada parcela de riego (nombre del cuartel y variedad, sector y tipo de riego, estado `activo`/`programado`/`en_pausa`, métricas de `Humedad`, `Lámina` y `Próxima ejecución`) y el resumen general cumpliendo `IrrigationDashboardDto`.
  - **Hecho cuando:** Las entidades son inmutables, soportan `copyWith` y compilan en Dart puro sin depender de `flutter/material.dart`.

- [ ] **T-07.2 — Implementar funciones puras de control hídrico y algoritmo del mapa con parámetro `"hoy"`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/domain/irrigation/irrigation_pure_logic.dart`
  - **RF que cubre:** `RF-07.1`, `RF-07.2`, `RF-07.3`, `RF-07.4`
  - **Descripción:** Implementar `computeIrrigationOverviewMetrics(parcelsList, hoy)`, `toggleParcelIrrigationStatus(parcelDto, hoy)`, `updateParcelIrrigationConfig(...)`, `registerNewIrrigationShift(...)` y `buildIrrigationDashboardStateMap(...)`.
  - **Hecho cuando:** Las funciones recalculan de forma determinista el contador de zonas activas, el porcentaje de humedad promedio del suelo y el horario del próximo turno respecto a `hoy`.

- [ ] **T-07.3 — Crear contrato ejecutable y suite `node --test` para el Control de Turnos de Riego** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/specs/spec-007-control-turnos-riego-parcelas/contracts/irrigation_logic_contract.mjs`, `apps/mobile/specs/spec-007-control-turnos-riego-parcelas/contracts/irrigation_logic.test.mjs`
  - **RF que cubre:** `RF-07.1` a `RF-07.4`
  - **Descripción:** Implementar las pruebas de contrato de `PLAN-007 §6.1` verificando el cálculo de zonas activas y humedad promedio, la alternancia `Iniciar / Pausar` por lote, la configuración de lámina/horario y el registro de un `Nuevo Turno` con parámetro `hoy`.
  - **Hecho cuando:** `node --test "e:\cepal ai sdd\cepal-ai\apps\mobile\specs\spec-007-control-turnos-riego-parcelas\contracts\irrigation_logic.test.mjs"` pasa con `0 fail`.

---

## Fase 2: Repositorio Local Mock y Controlador de Riego

- [ ] **T-07.4 — Implementar `IrrigationRepository` y `MockIrrigationRepository`** *(Est: 20 min)*
  - **Archivos:** `apps/mobile/lib/domain/irrigation/irrigation_repository.dart`, `apps/mobile/lib/data/irrigation/mock_irrigation_repository.dart`
  - **RF que cubre:** `RF-07.1`, `RF-07.2`, `RF-07.3`, `RF-07.4`
  - **Descripción:** Precargar cuarteles vitícolas realistas (ej. *Cuartel Norte · Cabernet Sauvignon*, *Parral Central · Moscatel*, *Cuartel Sur · Malbec*) en estados `Activo`, `Programado` y `En pausa` con soporte de actualización local Offline-First.
  - **Hecho cuando:** El repositorio Mock permite consultar, alternar estado, editar configuración y añadir turnos 100% sin red.

- [ ] **T-07.5 — Implementar `IrrigationControlController`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/controllers/irrigation/irrigation_control_controller.dart`
  - **RF que cubre:** `RF-07.1` a `RF-07.4`
  - **Descripción:** Orquestar `IrrigationDashboardReady`, `ParcelStateToggling`, `NewShiftModalOpen` y `ParcelConfigModalOpen`, exponiendo `toggleParcelShift(parcelId, hoy)`, `registerNewShift(payload, hoy)` y `updateParcelConfig(parcelId, waterDepthMm, nextExecution, hoy)`.
  - **Hecho cuando:** Al iniciar o pausar cualquier lote, el controlador actualiza inmediatamente la tarjeta del lote y el contador de zonas activas del panel superior.

---

## Fase 3: Construcción de Componentes UI de Riego

- [ ] **T-07.6 — Construir `IrrigationOverviewPanelWidget` (Panel superior con medidor gráfico de humedad)** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/irrigation/irrigation_overview_panel_widget.dart`
  - **RF que cubre:** `RF-07.1`
  - **Descripción:** Pintar el contador de zonas activas, el indicador gráfico vectorial de humedad promedio del suelo (`CustomPainter` estático sin animaciones pesadas), el horario del próximo turno y el botón destacado `Nuevo Turno` (`minHeight: 48 dp`).
  - **Hecho cuando:** El panel superior renderiza sus 4 elementos con contraste WCAG AAA e iconos vectoriales lineales sin emojis.

- [ ] **T-07.7 — Construir `ParcelIrrigationCardWidget` (Tarjetas por zona y controles por lote)** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/irrigation/parcel_irrigation_card_widget.dart`
  - **RF que cubre:** `RF-07.2`, `RF-07.3`
  - **Descripción:** Pintar en cada tarjeta el nombre del cuartel y variedad, sector y tipo de riego, etiqueta de estado (`Activo`, `Programado`, `En pausa`), las 3 métricas (`Humedad`, `Lámina`, `Próxima ejecución`) y los dos botones inferiores con iconos vectoriales lineales: `Iniciar / Pausar` y `Configurar` (`minHeight: 48 dp`, separación `12 dp`).
  - **Hecho cuando:** La tarjeta muestra todas las métricas en `tabular-nums` y los botones `Iniciar / Pausar` y `Configurar` disparan sus respectivos callbacks.

- [ ] **T-07.8 — Construir modales `IrrigationShiftModals` y ensamblar `IrrigationControlScreen`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/irrigation/irrigation_shift_modals.dart`, `apps/mobile/lib/ui/irrigation/irrigation_control_screen.dart`
  - **RF que cubre:** `RF-07.1`, `RF-07.3`, `RF-07.4`
  - **Descripción:** Crear las hojas inferiores opacas para registrar un `Nuevo Turno` y para `Configurar` los parámetros de riego de una parcela, integrando el panel superior y el `ListView.builder` de parcelas en `IrrigationControlScreen`.
  - **Hecho cuando:** El usuario puede pausar/iniciar cualquier turno, configurar la lámina de una parcela y agregar un nuevo turno viendo los cambios reflejados al instante en la interfaz.

---

## Fase 4: Verificación y Pruebas de Widgets

- [ ] **T-07.9 — Escribir y ejecutar Widget Tests de `SPEC-007`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/test/ui/irrigation/irrigation_control_screen_test.dart`
  - **RF que cubre:** `RF-07.1` a `RF-07.4`
  - **Descripción:** Verificar mediante `flutter test` el panel superior de estado general, las tarjetas de parcelas con sus métricas (`Humedad`, `Lámina`, `Próxima ejecución`), la alternancia de estado al pulsar `Iniciar / Pausar`, la edición en `Configurar` y el registro en `Nuevo Turno`.
  - **Hecho cuando:** `flutter test test/ui/irrigation/irrigation_control_screen_test.dart` y `flutter analyze` pasan al 100% sin errores ni warnings.
