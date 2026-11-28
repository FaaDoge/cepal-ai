# Tasks 003 — Integración con Vertex AI (Gemini 2.5 Flash) y Dictamen Agronómico para Tarija

Tareas ordenadas por dependencia (máx. 20–30 min por tarea), verificables con `pytest`.

- [x] **T01 — Definir esquemas del dictamen clínico (`ClinicalDictamen`) y conversación**
  - **Cubre**: RF-304, RF-305, RF-306
  - **Archivo**: `src/schemas/clinical.py`
  - **Detalle**: Crear `TreatmentRecipe20L`, `CarenciaAndLMR`, `ClinicalDictamen`, `ConversationalRequest` y `ConversationalResponse` exigiendo dosis por mochila de 20L y días de carencia.
  - **Hecho cuando**: Un test en `pytest` valida un dictamen completo de *Plasmopara viticola* y rechaza cualquier dictamen que omita la receta de 20L o el plazo de carencia/LMR.

- [x] **T02 — Implementar constructores puros de System Prompt de Tarija y User Prompt (`hoy` como parámetro)**
  - **Cubre**: RF-303, RF-305
  - **Archivo**: `src/ai/prompts.py`
  - **Detalle**: Implementar `build_tarija_system_prompt(hoy)` y `build_diagnostic_user_prompt(foliar_metrics, gate_metrics, hoy)` inyectando el `% de daño foliar`, morfología y contexto vitícola de Tarija.
  - **Hecho cuando**: Un test en `pytest` verifica que el prompt resultante contiene el porcentaje exacto calculado por Python, la fecha `hoy`, la referencia a Tarija y la exigencia de mochila de 20 litros.

- [x] **T03 — Implementar autenticación con Vertex AI (`gcp-credentials.json`) y empaquetado `types.Part.from_bytes`**
  - **Cubre**: RF-301, RF-302
  - **Archivo**: `src/ai/vertex_client.py`
  - **Detalle**: Configurar carga automática de credenciales desde `GOOGLE_APPLICATION_CREDENTIALS` / `gcp-credentials.json` (o ADC en Cloud Run) para el proyecto `minecraft-hardcore-508002` y la función `pack_image_part(jpeg_bytes)` con `mime_type="image/jpeg"`.
  - **Hecho cuando**: Un test en `pytest` comprueba que `pack_image_part` empaqueta los bytes JPEG en un objeto `types.Part` válido sin tocar disco.

- [x] **T04 — Implementar inferencia multimodal de diagnóstico con Gemini 2.5 Flash**
  - **Cubre**: RF-304, RF-305
  - **Archivo**: `src/ai/vertex_client.py`
  - **Detalle**: Implementar `diagnose_leaf_with_vertex()` que envía `[image_part, user_prompt]` al modelo `gemini-2.5-flash` con `system_instruction` y parsea la salida en `ClinicalDictamen`.
  - **Hecho cuando**: Un test en `pytest` con el cliente de Vertex AI mockeado verifica los parámetros exactos enviados a `gemini-2.5-flash` y retorna un objeto `ClinicalDictamen` tipado.

- [x] **T05 — Implementar consulta conversacional agronómica en Vertex AI**
  - **Cubre**: RF-306
  - **Archivo**: `src/ai/vertex_client.py`
  - **Detalle**: Implementar `ask_agronomist_conversation(question, history, hoy)` usando `gemini-2.5-flash` y el System Prompt de Tarija para responder dudas sobre tratamientos, carencia y manejo de la vid.
  - **Hecho cuando**: Un test en `pytest` con mock verifica que una pregunta de seguimiento conserva el contexto agronómico de Tarija y devuelve respuesta en español.

- [x] **T06 — Completar suite de tests unitarios de `spec003`**
  - **Cubre**: RF-301, RF-302, RF-303, RF-304, RF-305, RF-306
  - **Archivo**: `tests/test_spec003_vertex_ai.py`
  - **Detalle**: Cubrir patógenos principales (*Plasmopara viticola*, *Uncinula necator*, *Botrytis cinerea*, hoja sana) y validación de esquemas.
  - **Hecho cuando**: `pytest tests/test_spec003_vertex_ai.py` pasa al 100% sin realizar llamadas de red reales.
