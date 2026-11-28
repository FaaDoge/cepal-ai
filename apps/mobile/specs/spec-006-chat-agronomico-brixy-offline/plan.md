# PLAN-006: Plan Técnico de Implementación — Chat Agronómico con Brixy, Sugerencias Rápidas y Modo Sin Conexión (HU-06)

- **Especificación Base:** `apps/mobile/specs/spec-006-chat-agronomico-brixy-offline/spec.md`
- **Constitución Aplicada:** `apps/mobile/docs/constitution.md` (Artículos I al VI)
- **Alcance:** Exclusivamente Frontend (`apps/mobile/`). Cero código de producción escrito en esta fase.

---

## 0. Matriz de Requisitos Funcionales (RF) de `SPEC-006`

| Código RF | Descripción del Requisito Funcional (derivado de HU-06 / SPEC-006) | Criterio de Aceptación |
| :--- | :--- | :--- |
| **RF-06.1** | Cabecera de estado del asistente con identificación de **Brixy IA**, indicador de disponibilidad (**`En línea · Asistente Vitivinícola`** o **estado sin conexión**) y **versión del motor**. | `CA-01` |
| **RF-06.2** | Conversación estructurada con **burbujas diferenciadas** para consultas del viticultor y respuestas de Brixy IA que incluyen **tarjetas de acción agronómica** (*aplicación preventiva*, *manejo de vegetación* y *monitoreo*). | `CA-02` |
| **RF-06.3** | Fila de **sugerencias rápidas horizontales** encima de la barra de texto (incluyendo obligatoriamente **`Dosis azufre Oídio`** y **`Riego en envero`**) y barra de entrada con **botón de envío con icono vectorial lineal**. | `CA-03`, `CA-05` |
| **RF-06.4** | Recepción automática de contexto cuando el usuario pulsa **`Consultar a Brixy IA`** desde un Informe de Dictamen (`HU-04`). | `CA-04` |
| **RF-06.5** | Funcionamiento resiliente en **Modo Sin Conexión**: consulta de conversaciones previas guardadas localmente y generación de respuestas técnicas mediante el motor de protocolos locales cuando no hay red. | `CA-01`, `CA-04` |

---

## 1. Archivos a Crear o Modificar y su Responsabilidad

| Ruta del Archivo | Acción | Capa (Art. III) | Responsabilidad Única | RF Cubiertos |
| :--- | :--- | :--- | :--- | :--- |
| `apps/mobile/lib/domain/brixy_chat/brixy_action_card.dart` | Crear | Dominio | Entidades inmutables `BrixyActionCard` y enum `BrixyActionCategory` (`preventive_application`, `canopy_management`, `field_monitoring`) con claves de icono vectorial. | `RF-06.2` |
| `apps/mobile/lib/domain/brixy_chat/brixy_chat_message.dart` | Crear | Dominio | Entidades inmutables `BrixyChatMessage`, `BrixyAssistantStatus` y `QuickSuggestionChip`. | `RF-06.1`, `RF-06.2`, `RF-06.3`, `RF-06.5` |
| `apps/mobile/lib/domain/brixy_chat/brixy_pure_logic.dart` | Crear | Dominio | Funciones puras de resolución de protocolos agronómicos locales (Oídio, Mildiu, Botrytis, Riego en envero), inyección de contexto desde Dictamen (`HU-04`) y sellado temporal con `"hoy"` como parámetro. | `RF-06.1` a `RF-06.5` |
| `apps/mobile/lib/domain/brixy_chat/brixy_chat_repository.dart` | Crear | Dominio | Interfaz abstracta `BrixyChatRepository` (`getConversationSessions()`, `sendUserQuery()`, `injectDictamenContext()`). | `RF-06.2`, `RF-06.4`, `RF-06.5` |
| `apps/mobile/lib/data/brixy_chat/mock_brixy_chat_repository.dart` | Crear | Datos | Implementación `MockBrixyChatRepository` con base de conocimiento vitivinícola offline, tarjetas de acción estructuradas e historial de conversaciones previas. | `RF-06.2`, `RF-06.4`, `RF-06.5` |
| `apps/mobile/lib/controllers/brixy_chat/brixy_chat_controller.dart` | Crear | Controlador | Orquesta `BrixyChatState`, administra el envío por texto o chip rápido, alterna sesiones previas offline y libera `TextEditingController` y `ScrollController` en `dispose()`. | `RF-06.1` a `RF-06.5` |
| `apps/mobile/lib/ui/brixy_chat/brixy_status_header_widget.dart` | Crear | Presentación | Pinta la cabecera con nombre `Brixy IA`, badge `En línea · Asistente Vitivinícola` o `Sin conexión`, versión del motor y botón de conversaciones previas. | `RF-06.1`, `RF-06.5` |
| `apps/mobile/lib/ui/brixy_chat/brixy_action_card_widget.dart` | Crear | Presentación | Pinta las tarjetas de acción agronómica (*Aplicación Preventiva*, *Manejo de Vegetación*, *Monitoreo*) dentro de la respuesta de Brixy con iconos vectoriales. | `RF-06.2` |
| `apps/mobile/lib/ui/brixy_chat/brixy_message_bubble_widget.dart` | Crear | Presentación | Pinta las burbujas diferenciadas de usuario (derecha) y Brixy IA (izquierda + lista de `BrixyActionCardWidget`). | `RF-06.2`, `RF-06.4` |
| `apps/mobile/lib/ui/brixy_chat/brixy_quick_suggestions_and_input_bar.dart` | Crear | Presentación | Pinta la fila horizontal de sugerencias rápidas (`Dosis azufre Oídio`, `Riego en envero`, etc.) encima de la barra de texto y el botón de envío vectorial (`48x48 dp`). | `RF-06.3` |
| `apps/mobile/lib/ui/brixy_chat/brixy_chat_screen.dart` | Crear | Presentación | Pantalla principal de la pestaña `Agente IA` (`index: 2`). | `RF-06.1` a `RF-06.5` |
| `apps/mobile/specs/spec-006-chat-agronomico-brixy-offline/contracts/brixy_logic_contract.mjs` | Crear | Verificación Contract-First | Módulo puro de motor agronómico local y mapa de conversación ejecutable con `node --test`. | `RF-06.1` a `RF-06.5` |
| `apps/mobile/test/ui/brixy_chat/brixy_chat_screen_test.dart` | Crear | Testing | Pruebas unitarias y de widgets en Flutter verificando `CA-01` a `CA-05`. | `RF-06.1` a `RF-06.5` |

---

## 2. Funciones Puras de Lógica de Dominio (con `"hoy"` como parámetro)

1. **`resolveBrixyHeaderStatus(isNetworkAvailable, engineVersion, hoy)`** — *(Cubre `RF-06.1`, `RF-06.5`)*
   - **Entrada:** `isNetworkAvailable` (`bool`), `engineVersion` (`String`), `hoy` (timestamp ISO actual).
   - **Salida:** `{ assistantName: 'Brixy IA', availabilityLabel: String, availabilityMode: 'online' | 'offline_local', engineVersion: String, evaluatedAtIso: hoy }`.
   - **Regla:** Si `isNetworkAvailable == true`, `availabilityLabel` es exactamente `"En línea · Asistente Vitivinícola"`. Si es `false`, devuelve `"Sin conexión · Protocolos Locales Activos"`.

2. **`matchAgronomicProtocolResponse(queryText, attachedDictamenContext, isOffline, hoy)`** — *(Cubre `RF-06.2`, `RF-06.3`, `RF-06.4`, `RF-06.5`)*
   - **Entrada:** `queryText` (`String`), `attachedDictamenContext` (opcional desde `HU-04`), `isOffline` (`bool`), `hoy`.
   - **Salida:** Objeto inmutable `BrixyChatMessageDto` con `sender: 'brixy_assistant'`, `timestampIso: hoy`, `isOfflineGenerated: isOffline`, texto clínico claro y un arreglo de 3 `actionCards` estructuradas:
     - `preventive_application` (*Aplicación Preventiva / Dosis*)
     - `canopy_management` (*Manejo de Vegetación*)
     - `field_monitoring` (*Monitoreo en Cuartel/Lote*)
   - **Regla:** Reconoce determinísticamente las sugerencias rápidas (`"Dosis azufre Oídio"`, `"Riego en envero"`) y cualquier patología proveniente de un dictamen (*Mildiu*, *Oídio*, *Botrytis*, *Hoja Sana*).

3. **`buildQuickSuggestionsList(activeDictamenContext, hoy)`** — *(Cubre `RF-06.3`, `RF-06.4`)*
   - **Entrada:** `activeDictamenContext`, `hoy`.
   - **Salida:** Lista inmutable de chips de acceso rápido encabezada siempre por:
     1. `"Dosis azufre Oídio"`
     2. `"Riego en envero"`
     3. `"Protocolo preventivo Mildiu"`
     4. `"Manejo de canopia Botrytis"`

---

## 3. Algoritmo del Mapa en Pseudocódigo

Construye el **Mapa de Conversación Agronómica y Estado de Brixy (`BrixyChatViewModelMap`)** *(Cubre `RF-06.1`, `RF-06.2`, `RF-06.3`, `RF-06.4`, `RF-06.5`)*:

```text
ALGORITMO ConstruirMapaChatBrixy(messagesList, savedSessions, isOnline, engineVersion, draftInputText, injectedContext, hoy)
  ENTRADA:
    messagesList: Lista de mensajes de la conversación activa
    savedSessions: Lista de conversaciones previas almacenadas en el dispositivo
    isOnline: Booleano (disponibilidad de red)
    engineVersion: String (ej. "Brixy-Vitícola v2.1")
    draftInputText: Texto actual en la barra de entrada
    injectedContext: Objeto opcional proveniente de HU-04 ("Consultar a Brixy IA")
    hoy: Timestamp ISO-8601 del instante actual

  SALIDA:
    mapaChat: Mapa inmutable con cabecera, burbujas estructuradas, tarjetas de acción y sugerencias rápidas

  INICIO
    // 1. Construir Cabecera de Estado del Asistente [RF-06.1, RF-06.5]
    etiquetaDisponibilidad <- isOnline
      ? "En línea · Asistente Vitivinícola"
      : "Sin conexión · Protocolos Locales y Conversaciones Previas"

    mapaCabecera <- CREAR_MAPA(
      "assistantName": "Brixy IA",
      "assistantVectorIconKey": "brixy_vine_spark_vector",
      "availabilityLabel": etiquetaDisponibilidad,
      "isOnline": isOnline,
      "engineVersionLabel": engineVersion,
      "previousSessionsCount": Longitud(savedSessions)
    )

    // 2. Indexar y estructurar Burbujas de Conversación y Tarjetas de Acción [RF-06.2, RF-06.4]
    burbujasEstructuradas <- LISTA_VACIA()
    PARA CADA msg EN messagesList HACER
      esUsuario <- (msg.sender == "viticultor_user")
      tarjetasAccion <- LISTA_VACIA()

      SI NO esUsuario Y msg.actionCards != NULO ENTONCES
        PARA CADA card EN msg.actionCards HACER
          AGREGAR A tarjetasAccion CREAR_MAPA(
            "category": card.category, // preventive_application | canopy_management | field_monitoring
            "title": card.title,
            "recommendation": card.recommendation,
            "vectorIconKey": card.vectorIconKey
          )
        FIN PARA
      FIN SI

      AGREGAR A burbujasEstructuradas CREAR_MAPA(
        "messageId": msg.messageId,
        "isUserBubble": esUsuario,
        "alignment": esUsuario ? "RIGHT" : "LEFT",
        "text": msg.text,
        "timeLabel": FormatearHoraCampo(msg.timestampIso, hoy),
        "isOfflineBadgeVisible": (NO esUsuario Y msg.isOfflineGenerated),
        "attachedDictamenContext": msg.attachedDictamenContext,
        "actionCards": tarjetasAccion
      )
    FIN PARA

    // 3. Construir Sugerencias Rápidas Horizontales y Barra de Entrada [RF-06.3]
    sugerenciasRapidas <- [
      { "id": "sug_oidio",    "label": "Dosis azufre Oídio",      "vectorIconKey": "leaf_shield_vector" },
      { "id": "sug_envero",   "label": "Riego en envero",         "vectorIconKey": "water_drop_vector" },
      { "id": "sug_mildiu",   "label": "Control preventivo Mildiu", "vectorIconKey": "spray_protocol_vector" },
      { "id": "sug_botrytis", "label": "Ventilación por Botrytis", "vectorIconKey": "canopy_scissors_vector" }
    ]

    puedeEnviar <- (Longitud(RecortarEspacios(draftInputText)) > 0)

    RETORNAR CREAR_MAPA(
      "evaluatedAtIso": hoy,
      "header": mapaCabecera,
      "activeDictamenBanner": injectedContext,
      "messages": burbujasEstructuradas,
      "savedOfflineSessions": savedSessions,
      "quickSuggestions": sugerenciasRapidas,
      "inputBar": {
        "draftText": draftInputText,
        "placeholder": "Consultar protocolo, dosis o manejo a Brixy IA...",
        "sendButtonVectorIconKey": "send_arrow_vector",
        "sendButtonMinTouchDp": 48,
        "isSendEnabled": puedeEnviar
      }
    )
  FIN
```

---

## 4. Cómo se Pinta en la Interfaz (Renderizado Flutter UI)

1. **Cabecera de Estado de Brixy (`BrixyStatusHeaderWidget`) — *(Cubre `RF-06.1`, `RF-06.5`)*:**
   - Contenedor superior fijo con borde inferior sólido `1px`.
   - Izquierda: Avatar circular con icono vectorial lineal de Brixy IA + columna con título **`Brixy IA`** (`16 sp`, `FontWeight.w700`) y fila de estado con punto semafórico + texto **`En línea · Asistente Vitivinícola`** (o **`Sin conexión · Protocolos Locales`**).
   - Derecha: Chip compacto con la **versión del motor** (`v2.1`) y botón (`48x48 dp`) de historial de conversaciones previas offline.
2. **Lista de Conversación y Tarjetas de Acción (`BrixyMessageBubbleWidget` + `BrixyActionCardWidget`) — *(Cubre `RF-06.2`, `RF-06.4`)*:**
   - `ListView.builder` expandido en el área central.
   - **Burbuja del Viticultor (Derecha):** Fondo de color primario de alto contraste, texto claro, esquinas redondeadas `16 dp` (esquina inferior derecha `4 dp`). Si incluye contexto de dictamen (`HU-04`), pinta una etiqueta superior dentro de la burbuja: `"Dictamen: Mildiu · Cuartel Norte Lote 04"`.
   - **Burbuja de Brixy IA (Izquierda):** Superficie de tarjeta con borde sólido `1px`, texto introductorio y, debajo, una columna con las **Tarjetas de Acción Agronómica** (`BrixyActionCardWidget`):
     - Cada tarjeta de acción tiene un borde lateral izquierdo de `4 dp` de color de acento, icono vectorial lineal (`spray_shield_vector`, `vine_canopy_scissors_vector`, `magnifying_leaf_vector`), título en negrita (*Aplicación Preventiva*, *Manejo de Vegetación*, *Monitoreo*) y la recomendación técnica detallada.
3. **Sugerencias Rápidas y Barra de Entrada (`BrixyQuickSuggestionsAndInputBar`) — *(Cubre `RF-06.3`)*:**
   - Fija en la parte inferior encima del `BottomNavBar`:
     - **Fila 1 (Sugerencias Rápidas):** `SingleChildScrollView` horizontal con chips de acción (`minHeight: 44 dp`) encabezados por **`Dosis azufre Oídio`** y **`Riego en envero`**. Al tocar cualquiera, llama inmediatamente a `controller.sendQuickSuggestion(chip.label, hoy)`.
     - **Fila 2 (Entrada + Envío Vectorial):** `Row` con `Expanded(child: TextField(...))` y botón derecho cuadrado/redondeado (`48x48 dp`) con icono vectorial lineal de envío (`send_arrow_vector`, cero emojis).

---

## 5. Decisiones Técnicas Justificadas (y Alternativa Descartada)

| # | Decisión Técnica Elegida | Justificación (Constitución y Campo) | Alternativa Descartada y Por Qué | RF Cubiertos |
| :--- | :--- | :--- | :--- | :--- |
| **DT-06.1** | **Motor determinista de protocolos agronómicos locales como respaldo Offline-First** | En el parral sin cobertura 4G/5G, el viticultor no puede recibir un error `"No internet connection"` cuando necesita saber la dosis de azufre para Oídio o qué hacer con un dictamen crítico (Art. V.1). | **Alternativa descartada:** Bloquear el chat con una pantalla de error cuando no hay internet. Descartada porque viola directamente la HU-06 y el Artículo V de la Constitución. | `RF-06.2`, `RF-06.5` |
| **DT-06.2** | **Tarjetas de Acción tipadas en JSON (`actionCards`) en lugar de parsear Markdown complejo en tiempo de ejecución** | Renderizar widgets nativos `BrixyActionCardWidget` a partir de un arreglo tipado es mucho más rápido en celulares antiguos y garantiza legibilidad bajo el sol que un parser Markdown pesado. | **Alternativa descartada:** Incluir una librería de renderizado Markdown/HTML (`flutter_markdown` o `webview_flutter`) para cada burbuja. Descartada por alto consumo de RAM y dependencias innecesarias (Art. VI.2). | `RF-06.2` |
| **DT-06.3** | **Envío de un solo toque en las sugerencias rápidas (`Dosis azufre Oídio`, `Riego en envero`)** | Con guantes o bajo el sol, un solo toque en el chip resuelve la consulta en `< 100 ms` sin desplegar el teclado en pantalla (Art. V.2). | **Alternativa descartada:** Obligar al usuario a abrir siempre el teclado y escribir manualmente cada consulta. Descartada por ergonomía de campo. | `RF-06.3` |

---

## 6. Estrategia de Tests (`node --test` + `flutter test`)

### 6.1. Validación de Contratos y Lógica Pura con `node --test`
- **Archivo ejecutable:** `apps/mobile/specs/spec-006-chat-agronomico-brixy-offline/contracts/brixy_logic.test.mjs`
- **Comando:** `node --test "e:\cepal ai sdd\cepal-ai\apps\mobile\specs\spec-006-chat-agronomico-brixy-offline\contracts\brixy_logic.test.mjs"`
- **Casos de prueba cubiertos:**
  1. **[Test `RF-06.1`, `RF-06.5`]** `resolveBrixyHeaderStatus` con `hoy = "2026-11-28T12:00:00-04:00"` devuelve `"En línea · Asistente Vitivinícola"` cuando `isOnline = true`, y cambia al estado sin conexión conservando la versión del motor cuando `isOnline = false`.
  2. **[Test `RF-06.2`, `RF-06.3`]** `matchAgronomicProtocolResponse` ante `"Dosis azufre Oídio"` y `"Riego en envero"` devuelve respuestas estructuradas con las 3 tarjetas de acción (`preventive_application`, `canopy_management`, `field_monitoring`) e iconos vectoriales sin emojis.
  3. **[Test `RF-06.4`]** Cuando se inyecta un contexto de dictamen desde `HU-04`, `ConstruirMapaChatBrixy` adjunta los metadatos del lote y patógeno en la conversación.

### 6.2. Pruebas de Widgets en Flutter (`flutter test`)
- **Archivo:** `apps/mobile/test/ui/brixy_chat/brixy_chat_screen_test.dart`
- Verifica la cabecera de Brixy IA, los chips `"Dosis azufre Oídio"` y `"Riego en envero"`, el renderizado de las tarjetas de acción en las burbujas de respuesta y la consulta de sesiones previas en modo sin conexión.
