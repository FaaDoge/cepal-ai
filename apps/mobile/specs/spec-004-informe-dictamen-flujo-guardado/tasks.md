# TASKS-004: Desglose de Tareas — Informe de Dictamen Integrado al Flujo de Historial y Guardado (HU-04)

- **Especificación:** `apps/mobile/specs/spec-004-informe-dictamen-flujo-guardado/spec.md`
- **Plan Técnico:** `apps/mobile/specs/spec-004-informe-dictamen-flujo-guardado/plan.md`
- **Estimación por tarea:** 20–30 minutos máximo (en orden estricto de dependencia).

---

## Fase 1: Dominio, Contratos y Lógica Pura

- [ ] **T-04.1 — Definir entidades `FoliarDictamenReport`, `AgronomicPlanStep` y `BrixyConsultationContext`** *(Est: 20 min)*
  - **Archivos:** `apps/mobile/lib/domain/dictamen/foliar_dictamen_report.dart`
  - **RF que cubre:** `RF-04.2`, `RF-04.3`, `RF-04.4`, `RF-04.5`
  - **Descripción:** Modelar el informe de dictamen completo cumpliendo el esquema `FoliarDictamenReportDto` (nivel de riesgo `sana`/`alerta`/`critico`, porcentaje de confianza, severidad, lote, fecha/hora, nombre común y científico, agente causal, síntomas observados y pasos verificables del plan de manejo).
  - **Hecho cuando:** La entidad es 100% inmutable, soporta `copyWith` y serialización JSON sin importar `flutter/material.dart`.

- [ ] **T-04.2 — Implementar funciones puras del Dictamen y algoritmo del mapa con parámetro `"hoy"`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/domain/dictamen/dictamen_pure_logic.dart`
  - **RF que cubre:** `RF-04.1`, `RF-04.2`, `RF-04.3`, `RF-04.4`, `RF-04.5`
  - **Descripción:** Implementar `toggleManagementPlanStep(reportDto, stepId, hoy)`, `markDictamenAsSavedLocally(reportDto, hoy)`, `buildBrixyContextFromDictamen(reportDto, hoy)`, `formatDictamenTimestampForField(analyzedAtIso, hoy)` y `buildDictamenReportStateMap(reportDto, hoy)`.
  - **Hecho cuando:** Las funciones operan de forma determinista con el parámetro `hoy`, calculan el progreso `"X/Y verificados"` del checklist y construyen el contexto clínico completo para Brixy IA.

- [ ] **T-04.3 — Crear contrato ejecutable y suite `node --test` para el Informe de Dictamen** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/specs/spec-004-informe-dictamen-flujo-guardado/contracts/dictamen_logic_contract.mjs`, `apps/mobile/specs/spec-004-informe-dictamen-flujo-guardado/contracts/dictamen_logic.test.mjs`
  - **RF que cubre:** `RF-04.1` a `RF-04.5`
  - **Descripción:** Implementar las pruebas de contrato de `PLAN-004 §6.1` verificando el semáforo de riesgo, `cacheWidthPx: 480`, alternancia de casillas del plan de manejo, sellado de guardado local con `hoy` y generación del payload para Brixy IA.
  - **Hecho cuando:** `node --test "e:\cepal ai sdd\cepal-ai\apps\mobile\specs\spec-004-informe-dictamen-flujo-guardado\contracts\dictamen_logic.test.mjs"` pasa con `0 fail`.

---

## Fase 2: Repositorio Local Mock y Controlador del Dictamen

- [ ] **T-04.4 — Implementar `LocalDictamenRepository` y `MockLocalDictamenRepository`** *(Est: 20 min)*
  - **Archivos:** `apps/mobile/lib/domain/dictamen/local_dictamen_repository.dart`, `apps/mobile/lib/data/dictamen/mock_local_dictamen_repository.dart`
  - **RF que cubre:** `RF-04.4`, `RF-04.5`
  - **Descripción:** Crear el repositorio local compartido entre `HU-04` (Dictamen), `HU-05` (Listado de Historial) y `HU-02` (Contador de informes del Drawer), permitiendo guardar un dictamen en vista previa y actualizar sus pasos verificados.
  - **Hecho cuando:** Al guardar un nuevo dictamen en estado borrador, `isSavedLocally` pasa a `true` y el registro aparece inmediatamente en `getAllSavedDictamenes()`.

- [ ] **T-04.5 — Implementar `DictamenReportController`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/controllers/dictamen/dictamen_report_controller.dart`
  - **RF que cubre:** `RF-04.1`, `RF-04.4`, `RF-04.5`
  - **Descripción:** Orquestar `DictamenDraftPreview`, `DictamenChecklistUpdated`, `DictamenSavingLocal`, `DictamenSavedLocal` y `NavigatingToBrixyContext`, exponiendo `togglePlanStep(stepId, hoy)`, `saveDictamenLocally(hoy)` y `consultWithBrixy(hoy)`.
  - **Hecho cuando:** El controlador actualiza reactivamente el mapa de UI al marcar pasos del plan, persiste el dictamen en el repositorio local y emite el evento de navegación hacia la pestaña `Agente IA` (`HU-06`).

---

## Fase 3: Construcción de Componentes UI del Dictamen

- [ ] **T-04.6 — Construir `DictamenHeaderImageCard` (Cabecera, retroceso e imagen con badges)** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/dictamen/dictamen_header_image_card.dart`
  - **RF que cubre:** `RF-04.1`, `RF-04.2`
  - **Descripción:** Pintar el botón de retroceso hacia el listado de historial (`48x48 dp`), la fotografía comprimida de la hoja (`cacheWidth: 480`) y las etiquetas de alto contraste: nivel de riesgo (`Sana`/`Alerta`/`Crítico`), porcentaje de confianza, cuartel/lote y fecha/hora.
  - **Hecho cuando:** La tarjeta renderiza todos los metadatos sobre superficies opacas legibles al sol sin usar `BackdropFilter`.

- [ ] **T-04.7 — Construir `ClinicalResultsSection` y `CausalAgentAndSymptomsCards`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/dictamen/clinical_results_section.dart`, `apps/mobile/lib/ui/dictamen/causal_agent_and_symptoms_cards.dart`
  - **RF que cubre:** `RF-04.3`
  - **Descripción:** Pintar el nombre común y científico del patógeno, los medidores de *Confianza IA* y *Severidad*, la tarjeta de *Agente Causal* y la tarjeta de *Síntomas Observados* con iconos vectoriales lineales.
  - **Hecho cuando:** Los widgets muestran todos los datos clínicos con tipografía clara y números tabulares (`tabular-nums`).

- [ ] **T-04.8 — Construir `VerifiableManagementPlanList`, `DictamenActionFooter` y ensamblar `DictamenReportView`** *(Est: 30 min)*
  - **Archivos:** `apps/mobile/lib/ui/dictamen/verifiable_management_plan_list.dart`, `apps/mobile/lib/ui/dictamen/dictamen_action_footer.dart`, `apps/mobile/lib/ui/dictamen/dictamen_report_view.dart`
  - **RF que cubre:** `RF-04.1`, `RF-04.4`, `RF-04.5`
  - **Descripción:** Crear la lista interactiva de casillas del *Plan de Manejo Agronómico* (`minHeight: 48 dp` por fila) y el bloque inferior con el botón primario `Consultar a Brixy IA` y el botón `Guardar Dictamen`, integrando todo en `DictamenReportView`.
  - **Hecho cuando:** El usuario puede marcar/desmarcar pasos del plan, guardar el dictamen localmente o saltar a Brixy IA con el contexto cargado.

---

## Fase 4: Verificación y Pruebas de Widgets

- [ ] **T-04.9 — Escribir y ejecutar Widget Tests de `SPEC-004`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/test/ui/dictamen/dictamen_report_view_test.dart`
  - **RF que cubre:** `RF-04.1` a `RF-04.5`
  - **Descripción:** Verificar mediante `flutter test` la apertura del dictamen en la sección Historial tras un escaneo, la visualización de todos los campos clínicos, el marcado del checklist, el guardado local y la acción `Consultar a Brixy IA`.
  - **Hecho cuando:** `flutter test test/ui/dictamen/dictamen_report_view_test.dart` y `flutter analyze` pasan con 0 errores y 0 warnings.
