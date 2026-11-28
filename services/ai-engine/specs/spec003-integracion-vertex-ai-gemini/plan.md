# Plan 003 — Integración con Vertex AI (Gemini 2.5 Flash) y Dictamen Agronómico para Tarija

## 1. Mapeo de Requisitos Funcionales (RF) de `spec003`
- **RF-301**: Autenticación con Google Cloud / Vertex AI usando `google-genai` / `google-cloud-aiplatform` y `gcp-credentials.json` (`minecraft-hardcore-508002`) o credenciales del entorno de Cloud Run.
- **RF-302**: Empaquetado binario de los bytes optimizados de la imagen como `types.Part.from_bytes(data=jpeg_bytes, mime_type="image/jpeg")`.
- **RF-303**: Ensamblaje del System Prompt agronómico entrenado para **Tarija** inyectando las métricas calculadas por Python (`foliar_damage_percentage`, nitidez Laplaciana, ExG y características morfológicas).
- **RF-304**: Inferencia multimodal en **Gemini 2.5 Flash** (`gemini-2.5-flash`) capaz de reconocer morfología (haz/envés, esporulación, estado fenológico) y patógenos (*Plasmopara viticola* / Mildiú, *Uncinula necator* / Oídio, *Botrytis cinerea* / Podredumbre, etc.).
- **RF-305**: Dictamen clínico estructurado con nivel de severidad agronómica, receta comercial permitida con **dosis exacta para mochila fumigadora de 20 litros**, y alertas de **Plazos de Carencia y LMR** antes de la vendimia.
- **RF-306**: Soporte conversacional agronómico usando el mismo contexto de Tarija y Vertex AI para responder dudas de seguimiento del viticultor.

---

## 2. Archivos a Crear o Modificar y su Responsabilidad

| Archivo | Acción | Responsabilidad | RF Cubiertos |
| :--- | :--- | :--- | :--- |
| `src/schemas/clinical.py` | Crear | Esquemas tipados del dictamen clínico (`TreatmentRecipe20L`, `CarenciaAndLMR`, `ClinicalDictamen`, `ConversationalRequest`, `ConversationalResponse`). | RF-304, RF-305, RF-306 |
| `src/ai/prompts.py` | Crear | Funciones puras para construir el System Prompt agronómico de Tarija y ensamblar el prompt de usuario inyectando métricas matemáticas y fecha/época de vendimia (`hoy`). | RF-303, RF-305 |
| `src/ai/vertex_client.py` | Crear | Inicialización del cliente de Vertex AI con `gcp-credentials.json`, empaquetado `types.Part.from_bytes` (`image/jpeg`), llamada a `gemini-2.5-flash` para diagnóstico y modo conversacional. | RF-301, RF-302, RF-304, RF-306 |
| `tests/test_spec003_vertex_ai.py` | Crear | Tests deterministas con cliente mockeado para verificar empaquetado binario, inyección de métricas en el prompt, esquema de 20L/carencia/LMR y flujo conversacional sin gastar cuota real. | RF-301 a RF-306 |

---

## 3. Funciones Puras de Lógica

1. `build_tarija_system_prompt(hoy: str) -> str` (**RF-303, RF-305**)
   - Función pura que recibe la fecha actual `hoy` (formato ISO `YYYY-MM-DD`, para estimar proximidad a la época de vendimia en el Valle Central de Tarija, entre febrero y abril) y retorna el System Prompt agronómico con reglas estrictas de identificación (*Plasmopara viticola*, *Uncinula necator*, *Botrytis cinerea*), calibración obligatoria a **mochila de 20 litros**, plazos de carencia y LMR.
2. `build_diagnostic_user_prompt(foliar_metrics: FoliarAnalysisResult, gate_metrics: ControlGateMetrics, hoy: str) -> str` (**RF-303**)
   - Función pura que inyecta en texto estructurado el `% de daño foliar`, ratios de clorosis/necrosis, nitidez Laplaciana, índice ExG y la fecha `hoy` para que Gemini emita el dictamen JSON.
3. `pack_image_part(jpeg_bytes: bytes) -> types.Part` (**RF-302**)
   - Empaqueta `jpeg_bytes` usando `types.Part.from_bytes(data=jpeg_bytes, mime_type="image/jpeg")`.
4. `parse_clinical_dictamen(raw_model_text: str) -> ClinicalDictamen` (**RF-304, RF-305**)
   - Función pura que valida y parsea la salida JSON de Gemini 2.5 Flash garantizando la presencia de `pathogen_scientific_name`, `severity_level`, `treatment_recipe_20l` y `carencia_and_lmr`.

---

## 4. Algoritmo en Pseudocódigo

```text
FUNCIÓN diagnose_leaf_with_vertex(jpeg_bytes, foliar_metrics, gate_metrics, hoy, vertex_client):
    1. # Empaquetar imagen optimizada en binario (RF-302)
       image_part = types.Part.from_bytes(data=jpeg_bytes, mime_type="image/jpeg")

    2. # Ensamblar prompts con contexto de Tarija y métricas de Python (RF-303)
       system_prompt = build_tarija_system_prompt(hoy=hoy)
       user_prompt = build_diagnostic_user_prompt(
           foliar_metrics=foliar_metrics,
           gate_metrics=gate_metrics,
           hoy=hoy
       )

    3. # Inferencia Multimodal en Vertex AI con Gemini 2.5 Flash (RF-301, RF-304)
       respuesta = vertex_client.models.generate_content(
           model="gemini-2.5-flash",
           contents=[image_part, user_prompt],
           config=GenerateContentConfig(
               system_instruction=system_prompt,
               response_mime_type="application/json",
               response_schema=ClinicalDictamen,
               temperature=0.2
           )
       )

    4. # Validar y estructurar el dictamen clínico (RF-305)
       dictamen = parse_clinical_dictamen(respuesta.text)
       RETORNAR dictamen
```

---

## 5. Contrato en la Interfaz (Estructura del Dictamen)
- El dictamen devuelto por `diagnose_leaf_with_vertex` alimenta la clave `"clinical_dictamen"` del JSON final (`HTTP 200`) y el formateador de WhatsApp (**RF-305**), incluyendo siempre:
  - Patógeno científico y común + observaciones morfológicas (haz, envés, esporulación, estado fenológico).
  - Nivel de severidad (`Sano`, `Leve`, `Moderado`, `Severo`, `Crítico`).
  - Receta comercial permitida con **dosis exacta por mochila fumigadora de 20 litros**.
  - Plazo de carencia en días y advertencia de **LMR** según cercanía a la vendimia (`hoy`).

---

## 6. Decisiones Técnicas Justificadas y Alternativas Descartadas

| Decisión | Justificación | Alternativa Descartada |
| :--- | :--- | :--- |
| **`gemini-2.5-flash` vía Vertex AI (`google-genai`)** | Baja latencia multimodal, comprensión superior de esporulación/envés foliar y soporte nativo de `response_schema` JSON. | Entrenar una CNN clasificadora fija en PyTorch/TensorFlow (descartado porque no genera recetas contextualizadas ni explica plazos de carencia ni conversa). |
| **Parámetro `hoy` explícito en el constructor del prompt** | Permite calcular de forma determinista si la fecha actual está cerca de la vendimia en Tarija para reforzar las alertas de carencia y LMR. | Usar `datetime.now()` oculto dentro del prompt (descartado porque impide hacer tests unitarios reproducibles de época de vendimia). |
| **`types.Part.from_bytes` con `image/jpeg`** | Envía directamente el buffer JPEG redimensionado en RAM sin subir archivos previos a Cloud Storage. | Subir primero cada foto a un bucket GCS (`gs://`) (descartado porque añade latencia de red extra y almacenamiento innecesario). |

---

## 7. Estrategia de Tests (`pytest`)
- **Tests 100% deterministas (Principio 4 de la Constitución)**:
  1. **Test de Prompt de Tarija (`RF-303, RF-305`)**: Con `hoy="2026-02-15"` (época de vendimia en Tarija) y `foliar_damage_percentage=22.4`, verifica que el prompt inyecte `22.4%`, exija dosis para **20 litros**, carencia y LMR.
  2. **Test de Empaquetado Binario (`RF-302`)**: Verifica que `pack_image_part` cree un `Part` con `mime_type == "image/jpeg"` y los bytes exactos del buffer.
  3. **Test de Inferencia y Parseo con Mock (`RF-304, RF-305, RF-306`)**: Simula la respuesta de `gemini-2.5-flash` para *Plasmopara viticola* y *Uncinula necator* y verifica que `parse_clinical_dictamen` valide todos los campos obligatorios y el modo conversacional.
