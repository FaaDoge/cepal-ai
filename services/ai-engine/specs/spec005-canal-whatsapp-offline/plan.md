# Plan 005 — Integración con WhatsApp para Operación Offline en Campo

## 1. Mapeo de Requisitos Funcionales (RF) de `spec005`
- **RF-501**: Verificación y recepción del webhook de WhatsApp (`GET /webhook/whatsapp` y `POST /webhook/whatsapp`) para atender mensajes que el viticultor envió offline en campo y que WhatsApp entregó al recuperar señal.
- **RF-502**: Descarga de la imagen recibida por WhatsApp directamente en memoria RAM (`io.BytesIO`, sin tocar disco) y ejecución del pipeline completo (`spec001 -> spec002 -> spec003 -> spec004`).
- **RF-503**: Respuesta inmediata en español por WhatsApp cuando la imagen falla la Compuerta Óptica (`Laplaciano < 100`) o Botánica (`ExG < 12.0`), sin gastar llamadas a Vertex AI.
- **RF-504**: Formateo legible para campo y envío por WhatsApp del dictamen clínico completo (patógeno, `% de daño foliar`, severidad, receta para **mochila de 20 litros**, plazo de carencia y alerta **LMR**).
- **RF-505**: Soporte de mensajes de texto por WhatsApp para seguimiento conversacional agronómico con Gemini 2.5 Flash manteniendo el contexto de Tarija.

---

## 2. Archivos a Crear o Modificar y su Responsabilidad

| Archivo | Acción | Responsabilidad | RF Cubiertos |
| :--- | :--- | :--- | :--- |
| `src/schemas/whatsapp.py` | Crear | Esquemas de payload entrante del webhook de WhatsApp (imagen y texto) y mensaje saliente. | RF-501, RF-505 |
| `src/whatsapp/formatter.py` | Crear | Funciones puras para transformar un `FullDiagnosisResponse` o un `GateRejectionResponse` en texto claro en español con formato WhatsApp para el viticultor. | RF-503, RF-504 |
| `src/whatsapp/handler.py` | Crear | Lógica de procesamiento de eventos de WhatsApp: descarga de media en RAM (`BytesIO`), invocación del orquestador o del motor conversacional y despacho de respuesta. | RF-502, RF-503, RF-504, RF-505 |
| `src/main.py` | Modificar | Agregar rutas `GET /webhook/whatsapp` y `POST /webhook/whatsapp`. | RF-501 |
| `tests/test_spec005_whatsapp.py` | Crear | Suite de tests deterministas del webhook de WhatsApp (foto válida, foto borrosa, foto no vegetal, consulta de texto conversacional). | RF-501 a RF-505 |

---

## 3. Funciones Puras de Lógica

1. `format_whatsapp_gate_rejection(rejection: GateRejectionResponse) -> str` (**RF-503**)
   - Función pura que recibe el rechazo de `optical_gate` o `botanical_gate` y genera un mensaje breve en español pidiendo al viticultor tomar una nueva foto enfocada de la hoja.
2. `format_whatsapp_diagnosis_message(diagnosis: FullDiagnosisResponse) -> str` (**RF-504**)
   - Función pura que convierte el JSON de diagnóstico en una ficha clínica para WhatsApp con:
     - Patógeno identificado (nombre común y científico)
     - Daño foliar calculado (`%`) y nivel de severidad
     - Receta exacta para **mochila fumigadora de 20 litros**
     - Días de **Plazo de Carencia** y advertencia de **LMR** antes de la vendimia
3. `parse_whatsapp_incoming_event(payload: dict) -> WhatsAppIncomingMessage | None` (**RF-501, RF-505**)
   - Extrae de forma pura el teléfono remitente (`sender_phone`), tipo de mensaje (`image` o `text`), `media_id`/`media_url` o texto de la consulta.

---

## 4. Algoritmo en Pseudocódigo

```text
FUNCIÓN handle_whatsapp_webhook(payload_webhook, hoy, media_downloader_fn, whatsapp_sender_fn, vertex_client):
    1. evento = parse_whatsapp_incoming_event(payload_webhook)
       SI evento ES NULO:
           RETORNAR {"status": "ignored"}

    2. SI evento.tipo == "image":
           # Descargar bytes de la foto de WhatsApp directo a RAM (RF-502)
           image_bytes = media_downloader_fn(evento.media_id_or_url)
           resultado = run_full_analysis_pipeline(
               payload_imagen=image_bytes,
               hoy=hoy,
               vertex_client=vertex_client
           )
           SI resultado.status_code == 400:
               # Rechazo en Compuerta Óptica o Botánica (RF-503)
               texto_respuesta = format_whatsapp_gate_rejection(resultado.body)
           SINO SI resultado.status_code == 200:
               # Dictamen clínico completo (RF-504)
               texto_respuesta = format_whatsapp_diagnosis_message(resultado.body)
           SINO:
               texto_respuesta = "⏳ El servicio de análisis está ocupado. Reintentaremos en unos momentos."

           whatsapp_sender_fn(to=evento.sender_phone, text=texto_respuesta)
           RETORNAR {"status": "processed_image", "gate_passed": resultado.status_code == 200}

    3. SI evento.tipo == "text":
           # Consulta conversacional agronómica de seguimiento (RF-505)
           respuesta_ia = ask_agronomist_conversation(
               question=evento.text,
               history=obtener_historial_memoria(evento.sender_phone),
               hoy=hoy
           )
           whatsapp_sender_fn(to=evento.sender_phone, text=respuesta_ia)
           RETORNAR {"status": "processed_text"}
```

---

## 5. Contrato en la Interfaz (Mensaje en WhatsApp)
Ejemplo de salida generada por `format_whatsapp_diagnosis_message` en la interfaz de WhatsApp del productor (**RF-504**):
```text
🍇 *Dictamen Fitosanitario — Tarija*
• *Diagnóstico*: Mildiú de la vid (_Plasmopara viticola_)
• *Daño foliar medido*: 18.5% (Severidad: Moderado)
• *Observación*: Manchas de aceite en el haz y esporulación blanquecina en el envés.

🧪 *Receta (Mochila de 20 Litros)*:
• *Producto*: Metalaxil + Mancozeb / Oxicloruro de Cobre
• *Dosis exacta*: 50 g por mochila de 20 L de agua.

⚠️ *Carencia y LMR (Vendimia)*:
• *Plazo de carencia*: 21 días antes de cosechar. Respetar para no contaminar el vino ni la uva de mesa.

💬 _Responde a este mensaje si tienes dudas sobre la aplicación._
```

---

## 6. Decisiones Técnicas Justificadas y Alternativas Descartadas

| Decisión | Justificación | Alternativa Descartada |
| :--- | :--- | :--- |
| **Reutilizar el mismo orquestador en memoria (`run_full_analysis_pipeline`)** | Garantiza que las fotos de WhatsApp pasen exactamente por las mismas compuertas (Laplaciano >= 100, ExG >= 12.0) y cálculo foliar antes de llamar a Vertex AI. | Conectar el webhook de WhatsApp directo a Gemini sin pasar por las compuertas CV (descartado porque gastaría cuota en fotos borrosas o erróneas enviadas por chat). |
| **Inyección de `media_downloader_fn` y `whatsapp_sender_fn`** | Desacopla la lógica del proveedor de mensajería (Meta Cloud API / Twilio) y permite tests unitarios 100% offline. | Llamadas HTTP `requests.post` acopladas dentro del formateador (descartado porque viola el principio 3 de separación entre lógica e interfaz). |

---

## 7. Estrategia de Tests (`pytest`)
1. **Test de Rechazo por Compuerta en WhatsApp (`RF-503`)**: Simula webhook con imagen borrosa -> verifica que se envía mensaje de alerta por WhatsApp y 0 llamadas a Vertex AI.
2. **Test de Foto Válida en WhatsApp (`RF-502, RF-504`)**: Simula webhook con hoja afectada -> verifica que la respuesta enviada por WhatsApp incluye patógeno, `% de daño foliar`, dosis para **mochila de 20 litros** y **plazo de carencia/LMR**.
3. **Test de Seguimiento Conversacional (`RF-505`)**: Simula mensaje de texto `"¿Puedo aplicar si va a llover hoy en Tarija?"` -> verifica respuesta agronómica en español.
