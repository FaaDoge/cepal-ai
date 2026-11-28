# SPEC-006: Chat Agronómico con Brixy, Sugerencias Rápidas y Modo Sin Conexión (HU-06)

- **ID de Historia de Usuario:** `HU-06`
- **Módulo:** `apps/mobile` (`ui/brixy_chat/`, `domain/brixy_chat/`, `controllers/brixy_chat_controller.dart`)
- **Alcance Jurisdiccional:** Exclusivamente Frontend (`apps/mobile/`). Cumple con `apps/AGENTS.md` y `apps/mobile/docs/constitution.md`.

---

## 1. Objetivo y Contexto de Campo

> **Historia de Usuario (HU-06):**
> **Como** viticultor, **quiero** conversar con **Brixy IA** sobre protocolos preventivos, tratamientos o dictámenes escaneados, usar sugerencias rápidas y consultar conversaciones previas cuando no tenga red, **para** recibir asistencia vitivinícola clara en campo.

### Contexto Operativo (Viticultura / Terreno)
En el parral, escribir textos largos bajo el sol o con las manos ocupadas es incómodo y la cobertura celular suele caerse. **Brixy IA** actúa como el asistente vitivinícola de campo: permite tocar sugerencias rápidas de un solo toque (*"Dosis azufre Oídio"*, *"Riego en envero"*), recibe automáticamente el contexto cuando el usuario viene desde un Dictamen (`HU-04`), formatea sus respuestas con **tarjetas de acción agronómica estructuradas** (aplicación preventiva, manejo de vegetación, monitoreo) y funciona en **Modo Sin Conexión** (permitiendo consultar conversaciones previas y ofreciendo respuestas de protocolo fitosanitario local pre-cargado cuando no hay internet).

---

## 2. Requisitos Funcionales y de Interfaz (UI/UX)

### 2.1. Cabecera de Estado del Asistente (`BrixyAssistantHeader`)
- **Identificación del Asistente:** Nombre destacado **Brixy IA** acompañado de su icono vectorial lineal (sin emojis).
- **Indicador de Disponibilidad en Tiempo Real:**
  - Cuando hay red/API disponible: Badge verde de alto contraste `En línea · Asistente Vitivinícola`.
  - Cuando no hay red en el campo: Badge ámbar claro `Modo Sin Conexión · Protocolos Locales y Historial`.
- **Versión del Motor:** Etiqueta técnica compacta a la derecha (ej. `Motor Brixy-Agri v2.1`).
- **Selector / Acceso a Conversaciones Previas Offline:** Botón vectorial en la cabecera del asistente para consultar hilos o dictámenes consultados anteriormente sin conexión.

### 2.2. Conversación Estructurada (`BrixyMessageList`)
- **Burbujas Diferenciadas de Alto Contraste:**
  - **Consultas del Usuario:** Alineadas a la derecha, borde definido, fondo de acento primario con texto de máximo contraste, marca de hora y chip opcional de contexto si proviene de un dictamen (ej. `Contexto: Mildiu · Cuartel Norte Lote 04`).
  - **Respuestas de Brixy IA:** Alineadas a la izquierda, encabezadas por el icono vectorial de Brixy IA, texto agronómico claro y conciso.
- **Tarjetas de Acción Agronómica Integradas en las Respuestas de Brixy (`BrixyActionCard`):**
  - Las respuestas técnicas de Brixy incluyen tarjetas estructuradas con icono vectorial lineal, título de categoría y recomendación accionable:
    1. **Aplicación Preventiva / Curativa:** Dosis orientativa, ingrediente activo o producto de referencia (ej. Azufre mojable, Cobre, fungicida específico) y momento fenológico.
    2. **Manejo de Vegetación (Canopia):** Acciones culturales en el parral (deshoje, despampanado, ventilación de racimos).
    3. **Monitoreo y Seguimiento:** Umbral de daño y frecuencia de re-escaneo foliar sugerida.

### 2.3. Sugerencias Rápidas y Entrada de Mensajes
- **Fila de Accesos Rápidos Horizontales (*Quick Suggestion Chips*):**
  - Ubicada justo encima de la barra de entrada de texto (`height: 44 dp`).
  - Incluye chips táctiles con icono vectorial lineal, destacando obligatoriamente:
    - `Dosis azufre Oídio`
    - `Riego en envero`
    - (Más sugerencias contextuales como `Control preventivo Mildiu`, `Deshoje por Botrytis`).
  - Al tocar un chip, se envía o pre-carga inmediatamente la consulta sin obligar al viticultor a teclear bajo el sol.
- **Barra de Entrada de Texto y Envío:**
  - Campo de texto (`TextField`) con placeholder claro (`"Escribe tu consulta vitivinícola a Brixy..."`).
  - **Botón de Envío:** Botón táctil (`48x48 dp` mínimo) con **icono vectorial lineal de envío** (flecha/plano técnico vectorial, sin emojis).

---

## 3. Máquina de Estados de UI (`BrixyChatState`)

| Estado | Descripción | Comportamiento Visual |
| :--- | :--- | :--- |
| `ChatIdleOnline` | Asistente listo con conexión disponible. | Cabecera muestra `En línea · Asistente Vitivinícola`, historial de mensajes cargado y sugerencias rápidas habilitadas. |
| `ChatIdleOffline` | Asistente operando en el campo sin cobertura de red. | Cabecera muestra `Sin conexión · Protocolos Locales`, permite leer todas las conversaciones previas y responde a las sugerencias rápidas y patologías del catálogo usando la base agronómica local offline. |
| `ChatContextInjected` | El usuario llegó pulsando `Consultar a Brixy IA` desde un Dictamen (`HU-04`). | Inserta automáticamente una tarjeta de contexto del Dictamen y genera la respuesta clínica de Brixy con tarjetas de acción para el patógeno y lote detectados. |
| `ChatGeneratingResponse` | Procesando consulta del usuario o sugerencia rápida. | Indicador ligero de `"Brixy está redactando recomendaciones..."` (texto + icono estático o pulso discreto sin animaciones pesadas). |
| `ViewingPreviousSessions` | El usuario consulta conversaciones guardadas previamente en el dispositivo. | Despliega lista/selector de sesiones locales guardadas disponibles 100% offline. |

---

## 4. Contratos de Datos y Modelos de Dominio (DTO / JSON Schema)

### 4.1. Mensaje y Tarjetas de Acción de Brixy (`BrixyChatMessageDto`)
```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "BrixyChatMessageDto",
  "type": "object",
  "required": ["messageId", "sender", "text", "timestampIso", "isOfflineGenerated"],
  "properties": {
    "messageId": { "type": "string", "example": "MSG-2026-101" },
    "sender": { "type": "string", "enum": ["viticultor_user", "brixy_assistant"] },
    "text": {
      "type": "string",
      "example": "Para el control de Oídio (Erysiphe necator) en pre-envero, se recomienda el siguiente protocolo técnico:"
    },
    "timestampIso": { "type": "string", "format": "date-time" },
    "isOfflineGenerated": { "type": "boolean", "example": true },
    "attachedDictamenContext": {
      "type": "object",
      "nullable": true,
      "properties": {
        "dictamenId": { "type": "string" },
        "pathogenName": { "type": "string" },
        "blockAndLot": { "type": "string" },
        "confidencePercent": { "type": "integer" }
      }
    },
    "actionCards": {
      "type": "array",
      "description": "Tarjetas estructuradas de acción agronómica incluidas en respuestas de Brixy.",
      "items": {
        "type": "object",
        "required": ["category", "title", "recommendation", "vectorIconKey"],
        "properties": {
          "category": {
            "type": "string",
            "enum": ["preventive_application", "canopy_management", "field_monitoring"]
          },
          "title": { "type": "string", "example": "Aplicación Preventiva" },
          "recommendation": {
            "type": "string",
            "example": "Azufre mojable al 80% (200-300 g/hL) temprano en la mañana con temperatura menor a 28°C para evitar fitotoxicidad."
          },
          "vectorIconKey": {
            "type": "string",
            "enum": ["spray_shield_vector", "vine_canopy_scissors_vector", "magnifying_leaf_vector"]
          }
        }
      }
    }
  }
}
```

---

## 5. Arquitectura y Separación de Capas (Clean UI)

1. **`domain/brixy_chat/`:**
   - Entidades: `BrixyAssistantStatus`, `BrixyChatMessage`, `BrixyActionCard`, `BrixyActionCategory`, `QuickSuggestionPrompt`.
   - Interfaz: `BrixyChatRepository` (`getAssistantStatus()`, `getConversationHistory()`, `sendMessage(String text, {BrixyConsultationContext? context})`).
2. **`data/brixy_chat/`:**
   - `MockBrixyChatRepository`: Contiene la base de conocimiento agronómico local (protocolos detallados para *"Dosis azufre Oídio"*, *"Riego en envero"*, *Mildiu*, *Botrytis* y manejo de parrales) con sus respectivas **tarjetas de acción** (`Aplicación preventiva`, `Manejo de vegetación`, `Monitoreo`), más conversaciones previas persistidas localmente para pruebas en modo con y sin conexión.
3. **`controllers/brixy_chat/`:**
   - `BrixyChatController`: Gestiona el envío de mensajes, el disparo de sugerencias rápidas, la recepción de contexto desde `HU-04`, el cambio entre modo online/offline y la liberación de `TextEditingController` y `ScrollController`.
4. **`ui/brixy_chat/`:**
   - `BrixyChatScreen`:
     - `BrixyStatusHeaderWidget` (Nombre, disponibilidad En línea / Sin conexión y versión del motor).
     - `BrixyMessageBubbleWidget` + `BrixyActionCardWidget`.
     - `BrixyQuickSuggestionsRow` (`Dosis azufre Oídio`, `Riego en envero`, etc.).
     - `BrixyChatInputBar` (Campo de texto + botón de envío con icono vectorial).

---

## 6. Reglas de Rendimiento y Ergonomía en Campo (Constitución Art. IV y V)

- **Desplazamiento Eficiente:** La lista de mensajes usa `ListView.builder` para no instanciar burbujas fuera de pantalla.
- **Uso en Terreno con Una Mano:** Los chips de sugerencias rápidas (`Dosis azufre Oídio`, `Riego en envero`) están situados en la zona inferior accesible al pulgar para resolver dudas frecuentes sin abrir el teclado virtual.
- **Resiliencia Offline (Art. V.1):** Si el dispositivo no tiene internet al enviar una pregunta, Brixy responde inmediatamente con el motor de protocolos locales sin lanzar errores bloqueantes de red, dejando claro en la burbuja que es una respuesta del respaldo local.

---

## 7. Criterios de Aceptación y Pruebas (Verification & Testing)

- [ ] **CA-01 (Cabecera de Estado):** Muestra la identificación de `Brixy IA`, el indicador de disponibilidad (`En línea · Asistente Vitivinícola` o estado sin conexión) y la versión del motor.
- [ ] **CA-02 (Burbujas y Tarjetas de Acción):** La conversación diferencia visualmente las consultas del usuario de las respuestas de Brixy, y las respuestas de Brixy incluyen tarjetas de acción estructuradas (`Aplicación preventiva`, `Manejo de vegetación`, `Monitoreo`).
- [ ] **CA-03 (Sugerencias Rápidas y Envío Vectorial):** Muestra los accesos rápidos horizontales encima de la barra de texto (incluyendo explícitamente `Dosis azufre Oídio` y `Riego en envero`) y el botón de envío con icono vectorial.
- [ ] **CA-04 (Integración con Dictamen HU-04 y Modo Offline):** Recibe el contexto al pulsar `Consultar a Brixy IA` desde un dictamen y permite consultar conversaciones previas cuando no hay red.
- [ ] **CA-05 (Widget & Unit Tests):** Pruebas en `test/ui/brixy_chat/brixy_chat_screen_test.dart` verificando que al pulsar el chip `"Dosis azufre Oídio"` se añade la consulta y se renderizan las tarjetas de acción de Brixy.
