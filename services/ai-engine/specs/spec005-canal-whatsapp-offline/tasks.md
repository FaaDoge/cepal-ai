# Tasks 005 — Integración con WhatsApp para Operación Offline en Campo

Tareas ordenadas por dependencia (máx. 20–30 min por tarea), verificables con `pytest`.

- [x] **T01 — Definir esquemas de eventos entrantes y mensajes salientes de WhatsApp**
  - **Cubre**: RF-501, RF-505
  - **Archivo**: `src/schemas/whatsapp.py`
  - **Detalle**: Crear modelos `WhatsAppIncomingMessage` (`sender_phone`, `message_type`, `media_url_or_id`, `text_body`) y `WhatsAppOutgoingMessage`.
  - **Hecho cuando**: Un test en `pytest` parsea correctamente un payload de imagen y un payload de texto provenientes del webhook de WhatsApp.

- [x] **T02 — Implementar formateadores puros de mensajes de WhatsApp (éxito y rechazo de compuertas)**
  - **Cubre**: RF-503, RF-504
  - **Archivo**: `src/whatsapp/formatter.py`
  - **Detalle**: Implementar `format_whatsapp_gate_rejection(rejection)` y `format_whatsapp_diagnosis_message(diagnosis)` en español claro para campo.
  - **Hecho cuando**: Un test en `pytest` verifica que el texto formateado incluye el patógeno, el `% de daño foliar`, la dosis para **mochila de 20 litros** y la alerta de **carencia/LMR**.

- [x] **T03 — Implementar manejador del flujo WhatsApp (`handle_whatsapp_webhook`) en memoria RAM**
  - **Cubre**: RF-502, RF-503, RF-504, RF-505
  - **Archivo**: `src/whatsapp/handler.py`
  - **Detalle**: Descargar los bytes de la imagen en `io.BytesIO`, invocar `run_full_analysis_pipeline()` para fotos o `ask_agronomist_conversation()` para mensajes de texto, y despachar la respuesta al remitente.
  - **Hecho cuando**: Un test en `pytest` con descargador y emisor mockeados procesa una imagen encolada y una consulta de texto sin tocar el disco.

- [x] **T04 — Exponer endpoints `GET /webhook/whatsapp` y `POST /webhook/whatsapp` en FastAPI**
  - **Cubre**: RF-501
  - **Archivo**: `src/main.py`
  - **Detalle**: Implementar la verificación de reto (`hub.challenge`) en `GET /webhook/whatsapp` y recepción de eventos en `POST /webhook/whatsapp`.
  - **Hecho cuando**: Un test con `TestClient` verifica `GET /webhook/whatsapp` (`HTTP 200` con challenge) y `POST /webhook/whatsapp` (`HTTP 200`).

- [x] **T05 — Completar suite de tests unitarios y de integración del canal WhatsApp**
  - **Cubre**: RF-501, RF-502, RF-503, RF-504, RF-505
  - **Archivo**: `tests/test_spec005_whatsapp.py`
  - **Detalle**: Probar el ciclo completo offline-to-online: foto borrosa rechazada por compuerta, foto válida diagnosticada con receta 20L/carencia/LMR y pregunta conversacional posterior.
  - **Hecho cuando**: `pytest tests/test_spec005_whatsapp.py` pasa al 100% en verde.
