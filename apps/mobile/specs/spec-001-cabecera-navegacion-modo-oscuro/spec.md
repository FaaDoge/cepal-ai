# SPEC-001: Cabecera Global, Modo Oscuro y Barra de Navegación Inferior (HU-01)

- **ID de Historia de Usuario:** `HU-01`
- **Módulo:** `apps/mobile` (`ui/shell/`, `domain/navigation/`, `controllers/theme_controller.dart`)
- **Alcance Jurisdiccional:** Exclusivamente Frontend (`apps/mobile/`). Cumple con `apps/AGENTS.md` y `apps/mobile/docs/constitution.md`.

---

## 1. Objetivo y Contexto de Campo

> **Historia de Usuario (HU-01):**
> **Como** viticultor en campo, **quiero** alternar entre modo claro y oscuro desde la cabecera, ver mi estado y navegar entre las cuatro secciones principales, **para** operar con claridad bajo el sol o en bodega sin saturar la pantalla.

### Contexto Operativo (Viticultura / Terreno)
El usuario opera el teléfono móvil en dos entornos lumínicos extremos:
1. **A pleno sol en el parral/viñedo:** Requiere el **Modo Claro de Alto Contraste** (fondo claro limpio, tipografía oscura intensa, bordes definidos) para evitar el reflejo solar en pantallas de dispositivos antiguos.
2. **En bodega, galpón o turno nocturno de riego:** Requiere el **Modo Oscuro de Bajo Deslumbramiento** para no fatigar la vista y ahorrar batería en pantallas OLED/LCD.

La estructura global (*App Shell*) debe permanecer ultraligera, sin efectos de desenfoque (`BackdropFilter` prohibido por el Artículo IV de la Constitución) y con objetivos táctiles de al menos `48x48 dp` para uso con una sola mano.

---

## 2. Requisitos Funcionales y de Interfaz (UI/UX)

### 2.1. Barra Superior Fija (`CepalTopAppBar`)
- **Altura fija:** `56.0 dp` (más `SafeArea` superior del dispositivo).
- **Zona Izquierda:**
  - Botón de menú lateral (`Drawer` trigger) con icono vectorial lineal (`menu`), área táctil `48x48 dp`, `tooltip: 'Abrir panel de referencia y diagnóstico'`.
- **Zona Central:**
  - Marca **Cepal** acompañada de su icono vectorial lineal (hoja de vid / racimo estilizado vectorial, **prohibido usar emojis**).
  - Tipografía clara, peso `FontWeight.w700`, alto contraste.
- **Zona Derecha:**
  - **Botón de Modo Oscuro / Claro:** Alterna instantáneamente el tema global de la app. Muestra icono vectorial lineal de **Luna** cuando está en modo claro (acción: pasar a oscuro) e icono vectorial de **Sol** cuando está en modo oscuro (acción: pasar a claro). Área táctil `48x48 dp`.
  - **Botón de Perfil / Cuenta / Estado del Operador:** Icono vectorial lineal de usuario con indicador visual discreto de estado operativo (online/offline). Área táctil `48x48 dp`.

### 2.2. Barra de Navegación Inferior (`CepalBottomNavBar`)
- **Estructura fija de 4 pestañas**, ordenadas **exactamente** de izquierda a derecha como:
  1. `Índice 0` — **Escáner** (Icono vectorial lineal: visor/encuadre foliar).
  2. `Índice 1` — **Historial** (Icono vectorial lineal: reloj/lista de dictámenes).
  3. `Índice 2` — **Agente IA** (Icono vectorial lineal: chispa/burbuja técnica de Brixy IA).
  4. `Índice 3` — **Riego** (Icono vectorial lineal: gota hídrica/válvula de parcela).
- **Restricciones Visuales Estrictas:**
  - **Prohibición absoluta de emojis:** Todos los iconos deben ser vectores lineales (`CustomPainter`, `IconData` vectorial o SVG ligero precompilado).
  - Las 4 etiquetas (`Escáner`, `Historial`, `Agente IA`, `Riego`) deben ser siempre visibles debajo del icono para evitar ambigüedad en campo.
  - Uso de `IndexedStack` o preservación ligera de estado para evitar reconstruir pantallas completas al cambiar de pestaña, cuidando que la cámara en `Escáner` libere o pause su stream (`pausePreview()`) cuando el usuario navega a las pestañas `1`, `2` o `3` (Artículo IV de la Constitución).

---

## 3. Máquina de Estados de UI (`AppShellState`)

| Estado | Descripción | Comportamiento Visual |
| :--- | :--- | :--- |
| `ShellInitial` | Carga inicial de preferencias locales (tema y pestaña activa). | Renderiza el tema por defecto (`LightHighContrast`) en menos de 16ms sin splash bloqueante. |
| `ShellReady` | Estado operativo normal de la cabecera y barra inferior. | Muestra la pestaña activa (`activeTabIndex: 0..3`), el icono Sol/Luna sincronizado con `ThemeMode` y el badge de estado de conexión (`Offline` / `Online`). |
| `DrawerOpen` | El usuario pulsó el botón izquierdo de menú lateral. | Abre el panel lateral (`HU-02`) pausando temporalmente el visor de cámara si estaba en la pestaña `Escáner`. |
| `ThemeSwitching` | Transición inmediata entre Modo Claro y Modo Oscuro. | Cambio instantáneo (`Duration.zero` o `150ms` máximo sin shaders pesados) y persistencia local de la preferencia. |

---

## 4. Contratos de Datos y Modelos de Dominio (DTO / JSON Schema)

### 4.1. Enumeración de Pestañas Principales (`CepalMainTab`)
```dart
enum CepalMainTab {
  scanner,   // 0: "Escáner"
  history,   // 1: "Historial"
  aiAgent,   // 2: "Agente IA"
  irrigation // 3: "Riego"
}
```

### 4.2. Contrato de Estado Global de Cabecera y Preferencias (`AppShellPreferencesDto`)
```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "AppShellPreferencesDto",
  "type": "object",
  "required": ["themeMode", "activeTabIndex", "connectionStatus", "operatorProfile"],
  "properties": {
    "themeMode": {
      "type": "string",
      "enum": ["light_field_high_contrast", "dark_cellar_low_glare"],
      "description": "Modo visual activo para sol en campo o penumbra en bodega."
    },
    "activeTabIndex": {
      "type": "integer",
      "minimum": 0,
      "maximum": 3,
      "description": "0: Escáner, 1: Historial, 2: Agente IA, 3: Riego"
    },
    "connectionStatus": {
      "type": "string",
      "enum": ["offline_local_ready", "online_synced", "syncing"],
      "description": "Estado de conectividad actual visible en cabecera/perfil."
    },
    "operatorProfile": {
      "type": "object",
      "required": ["operatorId", "displayName", "assignedVineyard"],
      "properties": {
        "operatorId": { "type": "string", "example": "OP-01" },
        "displayName": { "type": "string", "example": "Viticultor Campo" },
        "assignedVineyard": { "type": "string", "example": "Parral Norte - Lote 4" }
      }
    }
  }
}
```

---

## 5. Arquitectura y Separación de Capas (Clean UI)

1. **`domain/shell/`:**
   - `CepalMainTab` (enum y metadatos de etiqueta/semántica).
   - `AppShellPreferences` (entidad inmutable).
   - `ShellPreferencesRepository` (interfaz abstracta para leer/guardar el modo oscuro y perfil local).
2. **`data/shell/`:**
   - `MockShellPreferencesRepository`: Implementación en memoria / almacenamiento clave-valor ligero para desarrollo y pruebas aisladas.
3. **`controllers/shell/`:**
   - `AppShellController` (`ChangeNotifier` / `ValueNotifier`): Expone `themeMode`, `currentTab`, `toggleThemeMode()`, `selectTab(CepalMainTab tab)` y notifica cuando se debe pausar la cámara en segundo plano.
4. **`ui/shell/`:**
   - `CepalAppShellScreen`: `Scaffold` raíz con `CepalTopAppBar`, `drawer` (conecta con `HU-02`), cuerpo principal y `CepalBottomNavBar`. Todos los sub-widgets estáticos declarados con constructores `const`.

---

## 6. Reglas de Rendimiento y Ergonomía en Campo (Constitución Art. IV y V)

- **Contraste WCAG AAA:**
  - *Modo Claro (Sol):* Fondo primario `#F8FAF6`, superficie de barra `#FFFFFF`, texto e iconos activos `#0F291E` (verde pizarra muy oscuro), acento primario `#1B6B3A`, borde divisor sólido `1px` `#D0DCD5` (sin sombras difusas costosas).
  - *Modo Oscuro (Bodega):* Fondo primario `#0D1612`, superficie de barra `#14221C`, texto e iconos activos `#ECFDF3`, acento primario `#4ADE80`, borde divisor sólido `1px` `#23392F`.
- **Cero Blurs / Cero Emojis:** Ni la barra superior ni la barra inferior pueden usar `BackdropFilter`, opacidad translúcida con blur ni caracteres emoji Unicode.
- **Áreas Táctiles:** Todos los iconos de acción en `CepalTopAppBar` y cada ítem de `CepalBottomNavBar` deben tener un `ConstrainedBox` o `SizedBox` mínimo de `48x48 dp`.

---

## 7. Criterios de Aceptación y Pruebas (Verification & Testing)

- [ ] **CA-01 (Cabecera Fija):** La barra superior muestra siempre el botón de menú lateral a la izquierda, la marca "Cepal" con icono vectorial al centro, y los botones de Modo Oscuro (luna/sol) y Perfil a la derecha.
- [ ] **CA-02 (Alternancia de Tema):** Al tocar el botón de Sol/Luna, la interfaz completa alterna inmediatamente entre Modo Claro y Modo Oscuro sin reiniciar la pestaña actual ni perder el estado.
- [ ] **CA-03 (Orden Exacto de Navegación):** La barra inferior presenta exactamente 4 pestañas en el orden: `Escáner`, `Historial`, `Agente IA`, `Riego`, usando únicamente iconografía vectorial lineal.
- [ ] **CA-04 (Navegación cruzada con HU-04):** El `AppShellController` permite que el flujo de `Escáner` redirija programáticamente a la pestaña `Historial` mostrando el Dictamen recién analizado (`HU-04`).
- [ ] **CA-05 (Widget Test):** Prueba automatizada en `test/ui/shell/app_shell_test.dart` que verifica la presencia de los 4 destinos, el cambio de icono Sol/Luna al pulsar el botón de tema y la apertura del panel lateral.
