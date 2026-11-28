# Spec 005 — Integración con WhatsApp para Operación Offline en Campo

## 1. Objetivo
Permitir que los viticultores en zonas rurales de Tarija con conectividad nula o intermitente utilicen el motor diagnóstico a través de **WhatsApp**: el productor toma la foto de la hoja o escribe su consulta en la app de WhatsApp sin señal (quedando encolada localmente en el teléfono), y en cuanto el dispositivo detecta cobertura, WhatsApp entrega el mensaje a nuestro servicio en Cloud Run para que la IA lo analice y responda por WhatsApp.

## 2. Flujo Técnico End-to-End con WhatsApp

### 2.1. Recepción del Webhook (`POST /webhook/whatsapp` y `GET /webhook/whatsapp`)
1. **Verificación de Webhook (`GET`)**: Valida el token de suscripción del proveedor de WhatsApp (WhatsApp Cloud API / Twilio).
2. **Recepción de Mensajes (`POST`)**:
   - **Caso A — Mensaje con Imagen (Foto de hoja de vid)**:
     - Extrae el identificador o URL de la imagen recibida y el número remitente del viticultor.
     - Descarga los bytes binarios de la imagen directamente en memoria RAM (`io.BytesIO`, sin guardar en disco).
   - **Caso B — Mensaje de Texto (Consulta Conversacional)**:
     - Extrae el texto del mensaje y el historial reciente de la sesión del remitente para responder dudas agronómicas con Gemini 2.5 Flash (`spec003`).

### 2.2. Ejecución del Pipeline de Visión + Vertex AI
Para toda foto recibida por WhatsApp se ejecuta exactamente el mismo flujo en memoria:
1. **Preprocesamiento Lanczos (`<= 800px`) y Compuertas (`spec001`)**:
   - Si falla la **Compuerta Óptica** (`Laplaciano < 100.0`), no se llama a Vertex AI y se responde por WhatsApp:
     > *"⚠️ La foto llegó borrosa o fuera de foco (nitidez: X). Por favor tome otra foto enfocando bien el haz o envés de la hoja de vid."*
   - Si falla la **Compuerta Botánica** (`ExG < 12.0`), no se llama a Vertex AI y se responde por WhatsApp:
     > *"⚠️ No detectamos una hoja de vid en la imagen. Por favor encuadre de cerca la hoja afectada."*
2. **Segmentación Foliar (`spec002`) + Inferencia en Vertex AI Gemini 2.5 Flash (`spec003`)**:
   - Calcula el `% de superficie foliar afectada` e invoca a Gemini 2.5 Flash con `gcp-credentials.json`.

### 2.3. Formateo y Respuesta por WhatsApp
El JSON del dictamen (`spec004`) se sintetiza en un mensaje claro y legible en campo para WhatsApp:
- **Diagnóstico y Patógeno**: Nombre común y científico.
- **Daño Foliar Calculado y Severidad**: `% de hoja afectada` + nivel de severidad.
- **Receta para Mochila de 20 Litros**: Producto comercial permitido en Tarija y dosis exacta por mochila de 20 L.
- **Alerta de Carencia y LMR**: Días antes de la vendimia para no contaminar uva de mesa ni vino.
- **Cierre Conversacional**: Invitación a responder al mensaje si tiene dudas sobre la aplicación o el estado fenológico.

## 3. Criterios de Aceptación y Tests
- [ ] Una foto enviada al webhook de WhatsApp que falle la compuerta óptica o botánica devuelve al usuario un mensaje explicativo en español sin invocar a Vertex AI.
- [ ] Una foto válida recibida por el webhook ejecuta la segmentación foliar + Gemini 2.5 Flash y envía la respuesta formateada con el `% de daño`, receta para **20 litros** y **plazo de carencia/LMR**.
- [ ] Un mensaje de texto posterior del mismo número recibe respuesta conversacional agronómica contextualizada para Tarija usando Vertex AI.
