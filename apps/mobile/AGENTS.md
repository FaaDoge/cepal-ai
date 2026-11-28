# Reglas y Convenciones del Proyecto (`apps/AGENTS.md`)

## Propósito del Proyecto
- Aplicación piloto ligera (Frontend y Diseño UI/UX) orientada al trabajo agrícola en campo para la captura y envío de fotografías de hojas de parrales y uvas, permitiendo diagnosticar si la planta está sana o qué enfermedad presenta.
- Diseñada específicamente para **funcionar de forma fluida en teléfonos móviles antiguos (baja gama / recursos limitados)** y bajo **condiciones de conectividad baja, inestable o intermitente en el campo**, complementada con un panel administrativo (`admin-panel`).

## Frontera de Trabajo y Permisos Estrictos (Scope Isolation)
- **Ámbito exclusivo permitido:** El agente y el desarrollador **ÚNICAMENTE** tienen permiso para crear, editar, mover o eliminar archivos dentro de:
  - `cepal-ai/apps/`
  - `cepal-ai/apps/mobile/`
  - `cepal-ai/apps/admin-panel/`
- **Zonas Prohibidas (Read-Only / Out of Scope):** Está estrictamente prohibido modificar `cepal-ai/services/` (backend/IA), configuraciones globales fuera de `apps/`, o cualquier carpeta ajena al frontend.
- **Control de versiones (Git):** Seguir estrictamente el protocolo definido en `cepal-ai/git.md` (trabajar únicamente en la rama asignada como `apps`, y **jamás** ejecutar `git push` o `git pull` sin advertir antes la rama origen, la rama destino y solicitar confirmación explícita; alerta máxima ante `production`, `main` o `master`).

## Stack Tecnológico y Puntos de Entrada
- **Lenguaje / Framework Principal (`apps/mobile`):** Flutter `3.50.x` / Dart `3.14.x` (Enfoque exclusivo en Frontend, UI/UX, captura/compresión de imagen, caché local y consumo de API/inferencia mediante contratos definidos).
- **Panel Administrativo (`apps/admin-panel`):** Frontend ligero para visualización y gestión de diagnósticos de parrales y uvas.
- **Puntos de entrada principales:**
  - App Móvil: `apps/mobile/lib/main.dart`
  - Panel Admin: `apps/admin-panel/` (según inicialización del módulo frontend)
- **Entorno de ejecución:** Windows (PowerShell). Al encadenar comandos o pasar argumentos en PowerShell, usar sintaxis compatible con PowerShell y rutas entrecomilladas debido a los espacios en `e:\cepal ai sdd`.

## Comandos Esenciales de Terminal
- **Inicialización de proyecto Flutter (si `apps/mobile` está vacío):** `flutter create --org org.cepal.ai --project-name cepal_vid_mobile "e:\cepal ai sdd\cepal-ai\apps\mobile"`
- **Compilación / Ejecución (`apps/mobile`):** `flutter run` (o `flutter build apk --release --split-per-abi` para generar APKs ultraligeros para dispositivos antiguos)
- **Pruebas unitarias y de widgets (`apps/mobile`):** `flutter test`
- **Linter / Formateador (`apps/mobile`):** `flutter analyze` y `dart format .`

## Reglas de Arquitectura e Invariantes (SDD + Rendimiento en Campo)
✅ Siempre: actualizar `MEMORY.md` al terminar cada tarea. 
- **Metodología SDD (Spec-Driven Development / Desarrollo Guiado por Especificaciones):**
  1. **Especificación antes que código:** Ninguna pantalla, flujo de cámara o integración de datos se implementa sin antes definir o actualizar su especificación clara (requisitos visuales, estados de UI: *Idle, Capturing, Compressing, OfflineQueued, Analyzing, Result, Error*, y contratos JSON esperados del backend).
  2. **Desacoplamiento Frontend / Backend:** Dado que nuestro alcance es estrictamente Frontend y Diseño en `apps/`, toda comunicación con los servicios de detección de enfermedades debe abstraerse detrás de interfaces/repositorios con *Mock Providers* basados en la especificación SDD, permitiendo desarrollar y probar toda la interfaz sin depender de que `services/` esté activo.
  3. **Separación de capas (Clean/MVVM en Flutter):** Separar estrictamente `ui/` (Widgets, pantallas, temas), `domain/` (modelos de diagnóstico de uva/parral, especificaciones de estado) y `data/` (adaptadores HTTP, cola offline, compresión de imagen).
- **Optimización para Celulares Antiguos (Low-End Devices):**
  - Evitar animaciones pesadas, *shaders* complejos, `BackdropFilter` (desenfoques en tiempo real) o reconstrucciones innecesarias del árbol de widgets (`const` constructors obligatorios siempre que sea posible).
  - Liberar recursos de cámara y memoria (`dispose()`) inmediatamente después de capturar la fotografía de la hoja o racimo.
  - Redimensionar y comprimir las imágenes en el dispositivo antes de mostrarlas en listas o enviarlas por red (evitar cargar imágenes RAW de alta resolución en RAM).
- **Diseño para Campo y Baja Conectividad (Offline-First & Field UX):**
  - **Alto contraste y legibilidad bajo el sol:** Paleta de colores con contraste elevado, tipografía clara y botones de área táctil amplia (mínimo `48x48 dp`) pensados para uso con una sola mano en el viñedo/parral.
  - **Resiliencia de red:** Manejo de *timeouts* largos, compresión agresiva pero útil para diagnóstico foliar, guardado local del historial/capturas pendientes cuando no hay señal, y retroalimentación visual clara del estado de conexión.
- **Skills de Referencia del Repositorio:** Aprovechar las habilidades locales instaladas en `.agents/skills/` (`flutter-apply-architecture-best-practices`, `flutter-build-responsive-layout`, `flutter-fix-layout-issues`, `design-mobile-apps`, `frontend-design`, `web-design-guidelines`).
- **Restricciones Generales:**
  - No instalar dependencias globales sin autorización; mantener `pubspec.yaml` con el mínimo de paquetes necesarios para no inflar el tamaño del APK ni el consumo de RAM.
  - No ejecutar servidores persistentes de forma desatendida.
  - **Modo Plan:** Planificar siempre en archivos Markdown (especificaciones SDD) dentro de `apps/` antes de refactorizaciones, creación de nuevas pantallas o ediciones complejas.
## Memoria 
- Al empezar, lee `MEMORY.md` para conocer el estado del proyecto y las decisiones tomadas. 
- Al terminar una tarea, actualízalo: estado actual, decisiones importantes (con su porqué) y errores a evitar. 
- Mantenlo breve (máximo ~50 líneas): resume o elimina lo que ya no aporte. 
- Si algo se convierte en una regla permanente, propón moverlo a `AGENTS.md` en lugar de dejarlo en la memoria. 
- No guardes nunca datos sensibles (claves, tokens, datos personales). 