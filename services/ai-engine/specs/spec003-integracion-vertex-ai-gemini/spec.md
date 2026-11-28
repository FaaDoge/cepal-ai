# Spec 003 — Integración con Vertex AI (Gemini 2.5 Flash) y Dictamen Agronómico para Tarija

## 1. Objetivo
Conectar el motor en Python con **Vertex AI (`gemini-2.5-flash`)** utilizando las credenciales de Google Cloud (`gcp-credentials.json` / entorno de Cloud Run) para realizar la inferencia multimodal sobre la imagen validada e inyectar las métricas matemáticas de daño foliar dentro de un **Rol Agronómico Contextualizado para Tarija**, además de soportar consultas conversacionales.

## 2. Autenticación y Configuración de Vertex AI
- **SDK Oficial**: `google-genai` / `google-cloud-aiplatform`.
- **Credenciales**:
  - En contenedor local / desarrollo: archivo `/home/faadoge/Documentos/sepal/services/ai-engine/gcp-credentials.json` (`project_id: minecraft-hardcore-508002`, cuenta de servicio `vertex-express@minecraft-hardcore-508002.iam.gserviceaccount.com`).
  - En Google Cloud Run: autenticación automática mediante las credenciales del entorno o variable `GOOGLE_APPLICATION_CREDENTIALS`.
- **Modelo**: `gemini-2.5-flash`.

## 3. Empaquetado Multimodal y Ensamblaje del Prompt
1. **Objeto Binario de Imagen**:
   - Los bytes JPEG optimizados en memoria (`<= 800px`) se empaquetan mediante `types.Part.from_bytes(data=jpeg_bytes, mime_type="image/jpeg")`.
2. **System Prompt Agronómico Contextualizado (Tarija, Bolivia)**:
   - Define a Gemini como un **Fitopatólogo e Ingeniero Agrónomo especialista en viticultura del Valle Central de Tarija, Bolivia**.
   - Instruye al modelo para analizar la morfología de la vid (haz y envés de la hoja), patrones biológicos complejos (esporulación fungosa, manchas de aceite/halos amarillos de **Mildiú** [*Plasmopara viticola*], polvo blanquecino/micelio de **Oídio** [*Uncinula necator* / *Erysiphe necator*], cuerpos negros o lesiones de **Podredumbre** [*Botrytis cinerea*], etc.) y el estado fenológico de la planta.
3. **Inyección de Métricas de Python en el Prompt**:
   - Python inyecta en el prompt de usuario los datos calculados en `spec001` y `spec002`:
     - Nitidez Laplaciana (`laplacian_variance`)
     - Índice de verdor botánico (`exg_mean`)
     - Porcentaje exacto de superficie foliar afectada (`foliar_damage_percentage`, desglose clorótico/necrótico y píxeles analizados)

## 4. Estructura del Dictamen Clínico Completo
Gemini 2.5 Flash debe devolver un dictamen clínico estructurado en español con los siguientes campos obligatorios:
1. **Identificación Fitosanitaria**:
   - Nombre común y nombre científico del patógeno (ej. *Plasmopara viticola*, *Uncinula necator*, hoja sana, u otro agente) y confianza diagnóstica.
   - Evidencia morfológica observada (haz/envés, esporulación, estado fenológico estimado).
2. **Nivel de Severidad Agronómica**:
   - Clasificación (`Sano`, `Leve`, `Moderado`, `Severo`, `Crítico`) correlacionada con el `% de daño foliar` medido por Python.
3. **Receta de Tratamiento Calibrada a 20 Litros**:
   - Producto comercial / ingrediente activo permitido para viticultura en Tarija.
   - **Dosis exacta calculada específicamente para una mochila fumigadora estándar de 20 litros** (en gramos o mililitros por mochila de 20 L) y modo de aplicación.
4. **Plazos de Carencia y LMR (Límites Máximos de Residuos)**:
   - Días de plazo de carencia obligatorios antes de la cosecha (*vendimia*).
   - Alerta explícita de riesgo de contaminación en vino o uva de mesa si la vendimia está próxima, indicando alternativas de bajo impacto si aplica.

## 5. Modo Conversacional Agronómico
- Además del análisis de imagen, el cliente de Vertex AI debe permitir enviar mensajes de seguimiento conversacional (con o sin imagen previa) usando el mismo System Prompt de Tarija y `gcp-credentials.json` para responder dudas del viticultor sobre aplicación, clima o manejo en campo.

## 6. Criterios de Aceptación y Tests
- [ ] El empaquetador construye `types.Part.from_bytes` con `mime_type="image/jpeg"` e inyecta el `% de daño foliar` en el prompt.
- [ ] El prompt exige explícitamente dosis para **mochila fumigadora de 20 litros**, **Plazo de Carencia** y **LMR** contextualizados para **Tarija**.
- [ ] La respuesta del modelo se valida contra un esquema estructurado que garantiza la presencia de patógeno, severidad, receta de 20L y alerta de carencia/LMR.
