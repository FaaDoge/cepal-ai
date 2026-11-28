# TASKS-006: Desglose de Tareas — Chat Agronómico con Brixy, Sugerencias Rápidas y Modo Sin Conexión (HU-06)

- **Especificación:** `apps/mobile/specs/spec-006-chat-agronomico-brixy-offline/spec.md`
- **Plan Técnico:** `apps/mobile/specs/spec-006-chat-agronomico-brixy-offline/plan.md`
- **Estimación por tarea:** 20–30 minutos máximo (en orden estricto de dependencia).

---

## Fase 1: Dominio, Contratos y Lógica Pura

- [ ] **T-06.1 — Definir entidades `BrixyActionCard`, `BrixyChatMessage` y `BrixyAssistantStatus`** *(Est: 20 min)*
  - **Archivos:** `apps/mobile/lib/domain/brixy_chat/brixy_action_card.dart`, `apps/mobile/lib/domain/brixy_chat/brixy_chat_message.dart`
  - **RF que cubre:** `RF-06.1`, `RF-06.2`, `RF-06.3`, `RF-06.5`
  - **Descripción:** Modelar los mensajes del chat, las tarjetas de acción agronómica (`preventive_application`, `canopy_management`, `field_monitoring`), el contexto adjunto de un dictamen y el estado del motor de Brixy IA cumpliendo `BrixyChatMessageDto`.
  - **Hecho cuando:** Las entidades son inmutables, no usan emojis en sus claves de iconos vectoriales y compilan sin errores.

- [ ] **T-06.2 — Implementar funciones puras del motor agronómico local y algoritmo del mapa con parámetro `"hoy"`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/domain/brixy_chat/brixy_pure_logic.dart`
  - **RF que cubre:** `RF-06.1`, `RF-06.2`, `RF-06.3`, `RF-06.4`, `RF-06.5`
  - **Descripción:** Implementar `resolveBrixyHeaderStatus(isNetworkAvailable, engineVersion, hoy)`, `matchAgronomicProtocolResponse(queryText, attachedDictamenContext, isOffline, hoy)`, `buildQuickSuggestionsList(activeDictamenContext, hoy)` y `buildBrixyChatStateMap(...)`.
  - **Hecho cuando:** Las consultas `"Dosis azufre Oídio"`, `"Riego en envero"` y los contextos de dictamen (*Mildiu*, *Oídio*, *Botrytis*, *Hoja Sana*) generan respuestas deterministas con 3 tarjetas de acción y timestamp `hoy`, tanto en modo online como sin conexión.

- [ ] **T-06.3 — Crear contrato ejecutable y suite `node --test` para el Chat Agronómico con Brixy** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/specs/spec-006-chat-agronomico-brixy-offline/contracts/brixy_logic_contract.mjs`, `apps/mobile/specs/spec-006-chat-agronomico-brixy-offline/contracts/brixy_logic.test.mjs`
  - **RF que cubre:** `RF-06.1` a `RF-06.5`
  - **Descripción:** Implementar las pruebas de contrato de `PLAN-006 §6.1` validando la cabecera (`En línea · Asistente Vitivinícola` vs sin conexión), las tarjetas de acción agronómica, los chips `Dosis azufre Oídio` y `Riego en envero`, y la inyección de contexto desde `HU-04`.
  - **Hecho cuando:** `node --test "e:\cepal ai sdd\cepal-ai\apps\mobile\specs\spec-006-chat-agronomico-brixy-offline\contracts\brixy_logic.test.mjs"` pasa con `0 fail`.

---

## Fase 2: Repositorio Local Offline y Controlador de Brixy

- [ ] **T-06.4 — Implementar `BrixyChatRepository` y `MockBrixyChatRepository` con conversaciones previas offline** *(Est: 20 min)*
  - **Archivos:** `apps/mobile/lib/domain/brixy_chat/brixy_chat_repository.dart`, `apps/mobile/lib/data/brixy_chat/mock_brixy_chat_repository.dart`
  - **RF que cubre:** `RF-06.2`, `RF-06.4`, `RF-06.5`
  - **Descripción:** Proveer la base local de protocolos vitivinícolas y un historial de conversaciones previas guardadas en el dispositivo para que el viticultor pueda consultarlas sin red.
  - **Hecho cuando:** El repositorio devuelve conversaciones previas y responde a nuevas consultas en `< 10 ms` aun cuando `isOnline == false`.

- [ ] **T-06.5 — Implementar `BrixyChatController` con recepción de contexto desde Dictamen (`HU-04`)** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/controllers/brixy_chat/brixy_chat_controller.dart`
  - **RF que cubre:** `RF-06.1` a `RF-06.5`
  - **Descripción:** Gestionar el envío de mensajes por texto o chip de sugerencia rápida, la inyección automática de `BrixyConsultationContext` al venir desde `HU-04`, el cambio entre sesiones previas offline y la liberación de `TextEditingController`/`ScrollController` en `dispose()`.
  - **Hecho cuando:** Al llamar a `receiveDictamenContext(contextDto, hoy)`, se agrega la consulta contextualizada del dictamen y la respuesta de Brixy con sus tarjetas de acción.

---

## Fase 3: Construcción de Componentes UI del Chat con Brixy

- [ ] **T-06.6 — Construir `BrixyStatusHeaderWidget` (Cabecera de disponibilidad y versión del motor)** *(Est: 20 min)*
  - **Archivos:** `apps/mobile/lib/ui/brixy_chat/brixy_status_header_widget.dart`
  - **RF que cubre:** `RF-06.1`, `RF-06.5`
  - **Descripción:** Pintar la identificación de `Brixy IA` con icono vectorial lineal, el indicador de disponibilidad (`En línea · Asistente Vitivinícola` o estado sin conexión), la versión del motor y el botón para abrir conversaciones previas guardadas.
  - **Hecho cuando:** La cabecera refleja claramente el modo en línea o sin conexión con contraste WCAG AAA.

- [ ] **T-06.7 — Construir `BrixyActionCardWidget` y `BrixyMessageBubbleWidget`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/brixy_chat/brixy_action_card_widget.dart`, `apps/mobile/lib/ui/brixy_chat/brixy_message_bubble_widget.dart`
  - **RF que cubre:** `RF-06.2`, `RF-06.4`
  - **Descripción:** Pintar las burbujas diferenciadas para consultas del usuario (derecha) y respuestas de Brixy (izquierda), renderizando dentro de las respuestas de Brixy las tarjetas estructuradas de acción (*Aplicación preventiva*, *Manejo de vegetación*, *Monitoreo*) con iconos vectoriales lineales.
  - **Hecho cuando:** Cada respuesta técnica de Brixy renderiza sus tarjetas de acción diferenciadas visualmente sin usar parsers Markdown pesados ni emojis.

- [ ] **T-06.8 — Construir `BrixyQuickSuggestionsAndInputBar` y ensamblar `BrixyChatScreen`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/lib/ui/brixy_chat/brixy_quick_suggestions_and_input_bar.dart`, `apps/mobile/lib/ui/brixy_chat/brixy_chat_screen.dart`
  - **RF que cubre:** `RF-06.1` a `RF-06.5`
  - **Descripción:** Crear la fila horizontal de sugerencias rápidas encima de la barra de texto (incluyendo `Dosis azufre Oídio` y `Riego en envero`), el campo de texto y el botón de envío con icono vectorial (`48x48 dp`), ensamblando la pantalla completa con `ListView.builder`.
  - **Hecho cuando:** Al tocar el chip `Dosis azufre Oídio` o `Riego en envero`, se envía inmediatamente la consulta y aparece la respuesta estructurada de Brixy IA.

---

## Fase 4: Verificación y Pruebas de Widgets

- [ ] **T-06.9 — Escribir y ejecutar Widget Tests de `SPEC-006`** *(Est: 25 min)*
  - **Archivos:** `apps/mobile/test/ui/brixy_chat/brixy_chat_screen_test.dart`
  - **RF que cubre:** `RF-06.1` a `RF-06.5`
  - **Descripción:** Verificar mediante `flutter test` la cabecera de Brixy IA, el toque en las sugerencias rápidas (`Dosis azufre Oídio`, `Riego en envero`), la aparición de las tarjetas de acción en la burbuja de respuesta y la visualización en modo sin conexión.
  - **Hecho cuando:** `flutter test test/ui/brixy_chat/brixy_chat_screen_test.dart` y `flutter analyze` pasan con 0 errores y 0 warnings.
