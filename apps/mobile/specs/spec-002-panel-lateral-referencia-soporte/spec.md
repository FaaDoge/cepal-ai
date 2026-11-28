# SPEC-002: Panel Lateral de Referencia, Diagnóstico Offline y Soporte (HU-02)

- **ID de Historia de Usuario:** `HU-02`
- **Módulo:** `apps/mobile` (`ui/drawer/`, `domain/reference/`, `controllers/drawer_diagnostics_controller.dart`)
- **Alcance Jurisdiccional:** Exclusivamente Frontend (`apps/mobile/`). Cumple con `apps/AGENTS.md` y `apps/mobile/docs/constitution.md`.

---

## 1. Objetivo y Contexto de Campo

> **Historia de Usuario (HU-02):**
> **Como** usuario en el viñedo sin conexión, **quiero** abrir el panel lateral para consultar el catálogo de patologías, verificar el estado del modelo local, leer la guía de captura y acceder a soporte o configuración de API, **para** diagnosticar con respaldo local y mantener la aplicación lista.

### Contexto Operativo (Viticultura / Terreno)
En medio del parral sin cobertura móvil, el viticultor necesita certeza de que el motor de detección foliar offline está cargado y operativo en su teléfono, cuánto espacio ocupan los informes locales, cómo tomar correctamente una foto de la hoja (haz y envés) bajo la luz del sol, y una referencia visual rápida de las patologías de la vid (*Mildiu*, *Oídio*, *Botrytis*, *Hoja Sana*).

---

## 2. Requisitos Funcionales y de Interfaz (UI/UX)

### 2.1. Cabecera del Panel y Catálogo Cepal
- **Cabecera del Drawer:** Identificación institucional de **Cepal** con icono vectorial y **botón de retorno/cierre** (`48x48 dp`) en la esquina superior para volver rápidamente a la vista activa.
- **Acceso Desplegable o Vista de *Catálogo de Enfermedades*:**
  - Tarjetas o acordeón ligero con las patologías clave del viñedo y la referencia saludable:
    1. **Mildiu de la vid (`Plasmopara viticola`):** Síntomas visuales clave ("mancha de aceite" amarillenta en el haz y pelusa blanquecina en el envés).
    2. **Oídio (`Erysiphe necator`):** Síntomas visuales clave (polvillo ceniciento blanco-grisáceo en haz/envés y abarquillamiento foliar).
    3. **Botrytis / Podredumbre Gris (`Botrytis cinerea`):** Síntomas visuales clave (necrosis marrón en bordes foliares en forma de "V" y moho grisáceo).
    4. **Hoja Sana (Referencia base):** Limbo verde uniforme, nervaduras limpias sin lesiones ni micelio.
  - Cada ítem muestra etiqueta de severidad típica, síntomas clave e iconografía vectorial ligera (sin cargar fotos RAW pesadas en RAM).

### 2.2. Diagnóstico Offline y Almacenamiento
- **Indicador de estado del *Modelo local foliar*:**
  - Etiqueta semafórica de alto contraste: `Activo offline` (Verde) con versión del modelo cuantizado local (ej. `TFLite Int8 v1.2 · Listo sin red`) o `Error / No cargado` (Rojo).
- **Indicador de estado de *Conexión Brixy IA*:**
  - Muestra claramente si el asistente está `Modo Local / Sin Red` (Ámbar/Verde informativo) o `En línea · Sincronizado`.
- **Contador de Informes Guardados:**
  - Muestra el número total de dictámenes almacenados en el dispositivo (ej. `24 informes guardados · 3.8 MB`).
- **Acción para *Liberar caché temporal*:**
  - Botón táctil (`minHeight: 48 dp`) que limpia archivos temporales de cámara/miniaturas descartadas **sin borrar** los dictámenes guardados por el usuario en su historial, mostrando un `SnackBar` de confirmación con los megabytes liberados.

### 2.3. Guía de Captura en Campo
Sección visual con **tres recomendaciones ilustradas con iconos vectoriales lineales** (sin emojis):
1. **Iluminación óptima sin sombras duras:** Evitar contraluz directo o sombra proyectada por el propio teléfono sobre la hoja.
2. **Encuadre centrado a 15–20 cm:** Mantener la hoja de vid completa dentro del marco guía a una distancia de 15 a 20 centímetros.
3. **Enfoque nítido con revisión del envés:** Asegurar que las nervaduras y manchas se vean definidas, revisando el envés de la hoja cuando se sospeche Mildiu u Oídio.

### 2.4. Soporte y Configuración
- **Botón *Contactar soporte agronómico*:**
  - Acción clara que abre la ficha de contacto técnico offline/teléfono/cola de consulta agronómica.
- **Sección desplegable para *Clave de API / Asistente en línea*:**
  - `ExpansionTile` ligero (sin animaciones pesadas) que permite introducir, enmascarar (`obscureText: true`), validar localmente o limpiar la clave de API para conectar con Brixy IA cuando el dispositivo recupere conexión.
  - **Seguridad (Constitución / AGENTS.md):** La clave nunca se registra en logs ni se expone en texto plano; en el `MockRepository` se maneja solo como estado simulado de configuración.

---

## 3. Máquina de Estados de UI (`ReferenceDrawerState`)

| Estado | Descripción | Comportamiento Visual |
| :--- | :--- | :--- |
| `DrawerLoading` | Lectura instantánea del estado del modelo local y almacenamiento. | Muestra esqueletos estáticos simples (sin efecto shimmer animado para ahorrar CPU en celulares antiguos). |
| `DrawerLoaded` | Estado principal con diagnóstico offline, catálogo, guía y soporte. | Muestra `Modelo local foliar: Activo offline`, estado de Brixy IA, contador de informes y secciones interactivas. |
| `ClearingTempCache` | El usuario pulsó "Liberar caché temporal". | Deshabilita brevemente el botón, ejecuta limpieza de archivos temporales y transiciona a `CacheClearedSuccess`. |
| `CacheClearedSuccess` | Caché temporal liberada con éxito. | Actualiza el indicador de almacenamiento y muestra mensaje de confirmación (`"Caché temporal liberada"`). |
| `CatalogExpanded` | El usuario despliega o abre el Catálogo de Enfermedades. | Muestra el detalle comparativo de Mildiu, Oídio, Botrytis y Hoja Sana con botón de retorno. |
| `ApiConfigSaving` | El usuario guarda o actualiza la configuración de Clave de API. | Valida formato no vacío, guarda localmente y actualiza el indicador de disponibilidad de Brixy IA. |

---

## 4. Contratos de Datos y Modelos de Dominio (DTO / JSON Schema)

### 4.1. Estado de Diagnóstico Offline y Catálogo (`OfflineDiagnosticsAndCatalogDto`)
```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "OfflineDiagnosticsAndCatalogDto",
  "type": "object",
  "required": [
    "foliarModelStatus",
    "brixyConnectionStatus",
    "savedReportsCount",
    "tempCacheSizeBytes",
    "captureGuidelines",
    "diseaseCatalog"
  ],
  "properties": {
    "foliarModelStatus": {
      "type": "object",
      "required": ["isReadyOffline", "label", "modelVersion"],
      "properties": {
        "isReadyOffline": { "type": "boolean", "example": true },
        "label": { "type": "string", "example": "Activo offline" },
        "modelVersion": { "type": "string", "example": "Cepal-Vid-Quant v1.4" }
      }
    },
    "brixyConnectionStatus": {
      "type": "object",
      "required": ["mode", "label", "hasApiKeyConfigured"],
      "properties": {
        "mode": { "type": "string", "enum": ["online", "offline_fallback", "unconfigured"] },
        "label": { "type": "string", "example": "Modo Offline · Base Local Activa" },
        "hasApiKeyConfigured": { "type": "boolean", "example": true }
      }
    },
    "savedReportsCount": {
      "type": "integer",
      "minimum": 0,
      "example": 18
    },
    "tempCacheSizeBytes": {
      "type": "integer",
      "minimum": 0,
      "example": 4194304
    },
    "captureGuidelines": {
      "type": "array",
      "minItems": 3,
      "maxItems": 3,
      "items": {
        "type": "object",
        "required": ["id", "title", "description", "vectorIconKey"],
        "properties": {
          "id": { "type": "string" },
          "title": { "type": "string" },
          "description": { "type": "string" },
          "vectorIconKey": { "type": "string", "enum": ["sun_optimal_light", "frame_15_20_cm", "leaf_underside_focus"] }
        }
      }
    },
    "diseaseCatalog": {
      "type": "array",
      "items": {
        "type": "object",
        "required": ["id", "commonName", "scientificName", "riskLevel", "keyVisualSymptoms", "leafSideFocus"],
        "properties": {
          "id": { "type": "string", "enum": ["mildiu", "oidio", "botrytis", "healthy"] },
          "commonName": { "type": "string", "example": "Mildiu de la Vid" },
          "scientificName": { "type": "string", "example": "Plasmopara viticola" },
          "riskLevel": { "type": "string", "enum": ["healthy", "alert", "critical"] },
          "keyVisualSymptoms": {
            "type": "array",
            "items": { "type": "string" }
          },
          "leafSideFocus": { "type": "string", "example": "Haz (mancha de aceite) y Envés (pelusa blanca)" }
        }
      }
    }
  }
}
```

---

## 5. Arquitectura y Separación de Capas (Clean UI)

1. **`domain/drawer/`:**
   - Entidades: `OfflineSystemStatus`, `DiseaseCatalogEntry`, `CaptureGuideline`.
   - Repositorio abstracto: `SystemReferenceRepository` (`getSystemStatus()`, `getDiseaseCatalog()`, `clearTemporaryCache()`, `updateApiKeyConfig(String apiKey)`).
2. **`data/drawer/`:**
   - `MockSystemReferenceRepository`: Provee el catálogo completo de patologías de vid (Mildiu, Oídio, Botrytis, Hoja Sana), las 3 reglas de captura en campo y simula la liberación de caché temporal.
3. **`controllers/drawer/`:**
   - `ReferenceDrawerController`: Gestiona la expansión del catálogo, el comando de limpiar caché temporal y el guardado seguro de la configuración de API sin bloquear el hilo de UI.
4. **`ui/drawer/`:**
   - `CepalReferenceDrawer`: Panel lateral desplazable (`ListView` con hijos `const` donde aplique) dividido en las 4 secciones de la HU-02:
     - `CatalogSectionWidget`
     - `OfflineDiagnosticsCardWidget`
     - `FieldCaptureGuideWidget`
     - `SupportAndApiConfigWidget`

---

## 6. Reglas de Rendimiento y Ergonomía en Campo (Constitución Art. IV y V)

- **Ilustraciones Vectoriales Ligeras:** Las referencias del catálogo de patologías y las 3 guías de captura usan iconos vectoriales lineales de alto contraste para no empaquetar megabytes de fotografías no comprimidas en el APK.
- **Liberación Real de Memoria:** La acción *Liberar caché temporal* debe invocar también `PaintingBinding.instance.imageCache.clear()` en Flutter para aliviar inmediatamente la memoria RAM en teléfonos antiguos.
- **Cierre de Teclado Limpio:** Al cerrar el desplegable de *Clave de API* o cerrar el panel lateral, se debe liberar el foco (`FocusScope.of(context).unfocus()`) y hacer `dispose()` del `TextEditingController`.

---

## 7. Criterios de Aceptación y Pruebas (Verification & Testing)

- [ ] **CA-01 (Catálogo Fitosanitario):** El panel lateral permite desplegar/consultar el *Catálogo de Enfermedades* incluyendo Mildiu, Oídio, Botrytis y referencia de Hoja Sana con síntomas visuales clave y botón de retorno.
- [ ] **CA-02 (Diagnóstico Offline y Caché):** Se visualizan los indicadores `Modelo local foliar (Activo offline)`, estado de `Conexión Brixy IA`, el contador de informes guardados y el botón funcional `Liberar caché temporal`.
- [ ] **CA-03 (Guía de Captura en 3 Pasos):** Se muestran las 3 recomendaciones con iconos vectoriales: iluminación óptima sin sombras duras, encuadre centrado a 15–20 cm y enfoque nítido con revisión del envés.
- [ ] **CA-04 (Soporte y API):** Incluye el botón `Contactar soporte agronómico` y la sección desplegable para configurar la `Clave de API / Asistente en línea`.
- [ ] **CA-05 (Widget & Unit Tests):** Pruebas en `test/ui/drawer/reference_drawer_test.dart` verificando el decremento a `0 MB` de la caché temporal al pulsar *Liberar caché temporal* sin alterar el contador de informes guardados.
