# SPEC-004: Informe de Dictamen Integrado al Flujo de Historial y Guardado (HU-04)

- **ID de Historia de Usuario:** `HU-04`
- **Módulo:** `apps/mobile` (`ui/dictamen/`, `domain/dictamen/`, `controllers/dictamen_report_controller.dart`)
- **Alcance Jurisdiccional:** Exclusivamente Frontend (`apps/mobile/`). Cumple con `apps/AGENTS.md` y `apps/mobile/docs/constitution.md`.

---

## 1. Objetivo y Contexto de Campo

> **Historia de Usuario (HU-04):**
> **Como** usuario, **quiero** que tras escanear o subir una foto la aplicación me dirija a la sección de **Historial** mostrando el informe de **Dictamen** y me permita decidir si guardarlo localmente o consultarlo con Brixy, **para** revisar el diagnóstico antes de conservarlo.

### Contexto Operativo (Viticultura / Terreno)
Una vez que el escáner (`HU-03`) procesa la hoja de vid, el viticultor no quiere que se llene la memoria de su teléfono con capturas accidentales o pruebas descartables. Por ello, la app cambia automáticamente a la pestaña **Historial** y despliega la vista detallada del **Informe de Dictamen** en estado de revisión (*Draft / Pre-guardado* o lectura de un dictamen existente). Allí el usuario evalúa la fotografía analizada, el patógeno detectado, la severidad y la lista verificable de manejo agronómico antes de pulsar **Guardar Dictamen** localmente o **Consultar a Brixy IA** trasladando todo el contexto clínico.

---

## 2. Requisitos Funcionales y de Interfaz (UI/UX)

### 2.1. Cabecera e Imagen Analizada
- **Barra de Cabecera del Dictamen:**
  - **Botón de retroceso** (`48x48 dp`, icono vectorial flecha izquierda) que regresa al listado general de Historial (`HU-05`).
  - Título claro: `Informe de Dictamen` y badge indicador de si el informe está `Sin guardar (Vista previa)` o `Guardado en dispositivo`.
- **Tarjeta de Fotografía de la Hoja Analizada:**
  - Renderiza la imagen comprimida de la hoja de vid (con `cacheWidth` fijo para proteger la RAM).
  - **Etiquetas superpuestas / adyacentes de alto contraste:**
    1. **Nivel de Riesgo (Semafórico):** `Sana` (Verde), `Alerta` (Ámbar) o `Crítico` (Rojo).
    2. **Porcentaje de Confianza:** Ej. `94% Confianza`.
    3. **Identificación de Ubicación:** Cuartel y Lote (ej. `Cuartel Norte · Lote 04`).
    4. **Fecha y Hora:** Formato legible en campo (ej. `28 Nov 2026 · 11:45`).

### 2.2. Resultados Clínicos y Plan de Manejo
- **Encabezado de Diagnóstico Clínico:**
  - **Nombre común del patógeno o estado:** Ej. `Mildiu de la Vid` (o `Oídio`, `Botrytis`, `Hoja de Vid Sana`).
  - **Nombre científico en cursiva:** Ej. *`Plasmopara viticola`*.
- **Indicadores Métricos Duales:**
  - **Indicador de Confianza IA:** Barra o medidor vectorial lineal (`0% - 100%`) con valor numérico grande.
  - **Indicador de Severidad:** Nivel de afectación foliar estimada (ej. `Media-Alta · 35% área foliar afectada` o `Nula · 0%` en hoja sana).
- **Tarjetas Clínicas Informativas:**
  1. **Tarjeta de *Agente Causal*:** Descripción técnica breve del hongo/patógeno y condiciones ambientales que lo favorecen (humedad relativa, temperatura en el parral).
  2. **Tarjeta de *Síntomas Observados*:** Lista con viñetas vectoriales de los signos detectados en la hoja analizada (ej. manchas cloróticas aceitosas en el haz, esporulación blanquecina en el envés).
- **Lista Verificable de *Plan de Manejo Agronómico*:**
  - Checklist interactiva (`CheckboxListTile` con área táctil `>= 48 dp` y alto contraste) donde el viticultor puede marcar las acciones recomendadas conforme las verifica en campo:
    - Ejemplo 1: `[ ] Inspeccionar envés en 10 plantas contiguas del mismo lote.`
    - Ejemplo 2: `[ ] Evaluar deshoje ligero en zona de racimos para mejorar aireación.`
    - Ejemplo 3: `[ ] Programar aplicación preventiva/curativa según protocolo técnico.`

### 2.3. Acciones de Cierre (Barra Inferior Fija o Bloque de Acción)
Dos botones de acción principales con iconografía vectorial lineal (`minHeight: 52 dp`):
1. **Botón Primario — *Consultar a Brixy IA*:**
   - Traslada automáticamente el contexto completo del dictamen (patógeno, nombre científico, confianza, severidad, cuartel/lote y síntomas) y cambia a la pestaña **Agente IA (`HU-06`)** iniciando o enriqueciendo la consulta agronómica.
2. **Botón de Acción — *Guardar Dictamen*:**
   - Persiste el informe (incluyendo las casillas marcadas del Plan de Manejo Agronómico y la miniatura comprimida) en el almacenamiento local del dispositivo.
   - Una vez guardado, el botón cambia su estado visual a `Dictamen Guardado Localmente` (con opción de actualizar si se marcan nuevos pasos del checklist) y actualiza los contadores de `HU-05` y `HU-02`.

---

## 3. Máquina de Estados de UI (`DictamenReportState`)

| Estado | Descripción | Comportamiento Visual |
| :--- | :--- | :--- |
| `DictamenDraftPreview` | El usuario acaba de llegar desde el Escáner (`HU-03`) con un análisis recién generado aún no guardado. | Muestra el informe completo, badge `"Nuevo análisis · Sin guardar"`, botón `Guardar Dictamen` habilitado y botón `Consultar a Brixy IA` activo. |
| `DictamenChecklistUpdated` | El usuario marcó o desmarcó pasos de la lista verificable de *Plan de Manejo Agronómico*. | Actualiza el progreso del plan (ej. `2/3 acciones verificadas`) y habilita guardar los cambios localmente. |
| `DictamenSavingLocal` | Guardando registro en la base local offline. | Indicador breve en el botón de guardado (< 200ms). |
| `DictamenSavedLocal` | El informe ya forma parte del Historial Local (`HU-05`). | Muestra confirmación `"Guardado en Historial Local"`, el botón refleja estado guardado y al pulsar retroceso aparece en el listado de `HU-05`. |
| `NavigatingToBrixyContext` | El usuario pulsó `Consultar a Brixy IA`. | Empaqueta el DTO `DictamenBrixyContextDto` y redirige a la pestaña `Agente IA` (`HU-06`). |

---

## 4. Contratos de Datos y Modelos de Dominio (DTO / JSON Schema)

### 4.1. Esquema Completo del Informe de Dictamen (`FoliarDictamenReportDto`)
```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "FoliarDictamenReportDto",
  "type": "object",
  "required": [
    "dictamenId",
    "isSavedLocally",
    "imagePath",
    "riskLevel",
    "confidencePercent",
    "severityLevel",
    "AffectedFoliarAreaPercent",
    "blockName",
    "lotName",
    "analyzedAtIso",
    "pathogenCommonName",
    "pathogenScientificName",
    "causalAgentDescription",
    "observedSymptoms",
    "agronomicManagementPlan"
  ],
  "properties": {
    "dictamenId": { "type": "string", "example": "DIC-2026-0042" },
    "isSavedLocally": { "type": "boolean", "example": false },
    "imagePath": { "type": "string", "example": "assets/mocks/leaf_mildiu_sample.jpg" },
    "riskLevel": {
      "type": "string",
      "enum": ["sana", "alerta", "critico"],
      "description": "Etiqueta semafórica: Sana (Verde), Alerta (Ámbar), Crítico (Rojo)."
    },
    "confidencePercent": { "type": "integer", "minimum": 0, "maximum": 100, "example": 94 },
    "severityLevel": { "type": "string", "enum": ["ninguna", "baja", "moderada", "alta", "severa"], "example": "alta" },
    "AffectedFoliarAreaPercent": { "type": "integer", "minimum": 0, "maximum": 100, "example": 35 },
    "blockName": { "type": "string", "example": "Cuartel Norte" },
    "lotName": { "type": "string", "example": "Lote 04" },
    "analyzedAtIso": { "type": "string", "format": "date-time", "example": "2026-11-28T11:45:00-04:00" },
    "pathogenCommonName": { "type": "string", "example": "Mildiu de la Vid" },
    "pathogenScientificName": { "type": "string", "example": "Plasmopara viticola" },
    "causalAgentDescription": {
      "type": "string",
      "example": "Oomiceto endoparásito obligado que prolifera con lluvias o rocío persistente y temperaturas entre 18°C y 25°C."
    },
    "observedSymptoms": {
      "type": "array",
      "items": { "type": "string" },
      "example": [
        "Manchas cloróticas translúcidas ('mancha de aceite') en el haz foliar.",
        "Eflorescencia blanquecina algodonosa en el envés coincidente con las lesiones."
      ]
    },
    "agronomicManagementPlan": {
      "type": "array",
      "items": {
        "type": "object",
        "required": ["stepId", "instruction", "isCompleted"],
        "properties": {
          "stepId": { "type": "string", "example": "STEP-01" },
          "instruction": { "type": "string", "example": "Inspeccionar envés foliar en 15 cepas adyacentes del Lote 04." },
          "isCompleted": { "type": "boolean", "example": false }
        }
      }
    }
  }
}
```

---

## 5. Arquitectura y Separación de Capas (Clean UI)

1. **`domain/dictamen/`:**
   - Entidades: `FoliarDictamenReport`, `AgronomicPlanStep`, `RiskLevel` (`sana`, `alerta`, `critico`), `BrixyConsultationContext`.
   - Interfaz: `LocalDictamenRepository` (`saveDictamen(FoliarDictamenReport report)`, `updatePlanStep(String dictamenId, String stepId, bool completed)`).
2. **`data/dictamen/`:**
   - `MockLocalDictamenRepository`: Almacena los dictámenes en memoria / persistencia local ligera y los comparte de forma reactiva con el listado de Historial (`HU-05`) y el contador del Panel Lateral (`HU-02`).
3. **`controllers/dictamen/`:**
   - `DictamenReportController`: Maneja el estado del dictamen activo en la pestaña Historial, alterna los checks del plan de manejo, ejecuta `saveToLocalHistory()` y dispara `consultWithBrixy()`.
4. **`ui/dictamen/`:**
   - `DictamenReportView`: Vista integrada dentro del flujo de la pestaña **Historial** con:
     - `DictamenHeaderImageCard`
     - `ClinicalResultsSection` (Nombre común/científico, Confianza IA, Severidad)
     - `CausalAgentAndSymptomsCards`
     - `VerifiableManagementPlanList`
     - `DictamenActionFooter` (`Consultar a Brixy IA` + `Guardar Dictamen`)

---

## 6. Reglas de Rendimiento y Ergonomía en Campo (Constitución Art. IV y V)

- **Navegación sin Duplicación de Pila:** Al terminar el escaneo en `HU-03`, el cambio a la pestaña `Historial` mostrando el `DictamenReportView` se realiza actualizando el estado del `HistoryTabFlowController` (`showingDetail: true, activeReport: newReport`), de modo que el botón de retroceso regrese limpiamente al listado de Historial (`HU-05`) sin apilar rutas pesadas en el `Navigator`.
- **Semáforo de Alto Contraste:** Las etiquetas de nivel de riesgo (`Sana`, `Alerta`, `Crítico`) combinan color de alto contraste + icono vectorial distinto + texto explícito para garantizar accesibilidad plena bajo luz solar.

---

## 7. Criterios de Aceptación y Pruebas (Verification & Testing)

- [ ] **CA-01 (Redirección Automática desde Escáner):** Tras escanear o subir una foto en `HU-03`, la app sitúa al usuario en la pestaña **Historial** mostrando directamente el informe de **Dictamen**.
- [ ] **CA-02 (Cabecera e Imagen con Metadatos):** Se visualiza el botón de retroceso al listado de historial, la foto de la hoja con etiquetas de nivel de riesgo, porcentaje de confianza, lote y fecha/hora.
- [ ] **CA-03 (Resultados Clínicos y Plan Verificable):** Se muestran el nombre común y científico del patógeno, indicadores de *Confianza IA* y *Severidad*, tarjetas de *Agente Causal* y *Síntomas Observados*, y la lista verificable interactiva de *Plan de Manejo Agronómico*.
- [ ] **CA-04 (Acciones de Cierre):** El botón `Guardar Dictamen` persiste el informe en el historial local (`HU-05`), y el botón `Consultar a Brixy IA` navega a la pestaña `Agente IA` (`HU-06`) llevando el contexto del dictamen.
- [ ] **CA-05 (Widget & Unit Tests):** Pruebas en `test/ui/dictamen/dictamen_report_view_test.dart` comprobando el marcado del checklist agronómico, el guardado local y el envío de contexto a Brixy.
