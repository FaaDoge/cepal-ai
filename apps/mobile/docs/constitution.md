# Constitución del Proyecto Frontend (`apps/docs/constitution.md`)

> **Naturaleza de este documento:** Este es el documento constitucional raíz de la capa Frontend (`apps/`). Define los **principios innegociables, límites jurisdiccionales y estándares técnicos inamovibles** que gobiernan todo el diseño, arquitectura y código del piloto de detección fitosanitaria en hojas de parrales y uvas. Ninguna especificación (Spec), tarea o implementación puede contradecir esta Constitución.

---

## Artículo I. Límites Jurisdiccionales y Alcance Estricto (Scope Boundaries)

1. **Frontera Física del Código:**
   - Todo desarrollo, diseño, prueba y documentación pertenece **exclusivamente** al directorio `cepal-ai/apps/` (específicamente `apps/mobile/`, `apps/admin-panel/` y `apps/docs/`).
   - **Prohibición Absoluta:** Queda estrictamente prohibido crear, modificar o eliminar archivos en `cepal-ai/services/` (`ai-engine`, `backend-node`) o en la configuración global fuera de `apps/`.
2. **Responsabilidad Exclusiva de Frontend y Diseño UI/UX:**
   - Nuestra misión se limita a la experiencia de usuario, interfaz visual, captura/preprocesamiento ligero de imagen en el cliente, gestión de estado, almacenamiento local (offline-first) y consumo de contratos de API.
   - El entrenamiento de modelos de IA, inferencia pesada en servidor o lógica de base de datos centralizada están fuera de nuestro límite; el frontend se comunica con ellos únicamente a través de **contratos e interfaces bien definidas**.

---

## Artículo II. Metodología SDD (Spec-Driven Development)

1. **Ningún Código sin Especificación Previa:**
   - Está prohibido escribir código de producción para una pantalla, componente complejo o flujo sin que exista antes su especificación formal en `apps/docs/` (o carpeta de specs correspondiente).
2. **Contenido Mínimo de una Especificación (Spec):**
   - **Objetivo y Contexto de Campo:** Qué problema resuelve para el agricultor/técnico vitícola o administrador.
   - **Máquina de Estados de UI:** Definición explícita de todos los estados posibles (`Idle`, `Capturing`, `Compressing`, `OfflineQueued`, `Analyzing`, `ResultHealthy`, `ResultDiseased`, `Error`).
   - **Contrato de Datos (DTO / JSON Schema):** Estructura exacta de entrada y salida esperada del backend.
   - **Criterios de Aceptación:** Condiciones verificables para dar la funcionalidad por terminada.
3. **Desarrollo Independiente mediante Mocks (Contract-First):**
   - Toda integración externa debe implementarse primero contra un `MockRepository` o proveedor simulado fiel a la especificación. El frontend debe ser 100% funcional, navegable y demostrable sin necesidad de que el backend real esté encendido.

---

## Artículo III. Separación Estricta de Lógica e Interfaz (Clean UI Architecture)

1. **Aislamiento de Capas (Regla de Dependencia):**
   - **Capa de Presentación (`ui/`):** Contiene únicamente Widgets, pantallas, temas y animaciones ligeras. **Prohibido** incluir llamadas HTTP, consultas a almacenamiento local, compresión de archivos o lógica de negocio dentro de un Widget o método `build()`.
   - **Capa de Estado / Presentadores (`controllers/` o `viewmodels/`):** Orquesta los estados de la interfaz y conecta la vista con el dominio.
   - **Capa de Dominio (`domain/`):** Entidades puras en Dart (ej. `LeafSample`, `DiseaseDiagnosis`, `SyncStatus`), casos de uso e interfaces abstractas de repositorios. No depende de paquetes externos ni de `flutter/material.dart`.
   - **Capa de Datos (`data/`):** Implementaciones concretas de repositorios (API REST, Mock, caché local, compresión de cámara).
2. **Componentes Tontos (Dumb Widgets) y Estado Inmutable:**
   - Los widgets visuales deben recibir datos por constructor y emitir eventos mediante callbacks (`VoidCallback`, `ValueChanged<T>`), facilitando su previsualización y testeo aislado.

---

## Artículo IV. Estándares Inamovibles de Rendimiento (Celulares Antiguos / Low-End)

1. **Presupuesto de Memoria y CPU:**
   - **Prohibición de Efectos Costosos:** Queda prohibido el uso de `BackdropFilter` (desenfoques en tiempo real), sombras múltiples dinámicas, shaders pesados o animaciones continuas no esenciales que degraden los FPS en GPUs móviles antiguas.
   - **Inmutabilidad de Widgets:** Uso obligatorio de constructores `const` en todos los widgets estáticos para evitar reconstrucciones innecesarias del árbol de elementos.
   - **Gestión Estricta del Ciclo de Vida:** Todo controlador (`CameraController`, `TextEditingController`, `AnimationController`, `StreamSubscription`) debe liberarse obligatoriamente en el método `dispose()`.
2. **Tratamiento de Imágenes de Hojas y Uvas:**
   - **Nunca procesar ni retener imágenes RAW en memoria:** Toda fotografía capturada debe redimensionarse y comprimirse inmediatamente a una resolución óptima para inferencia (ej. máx. `1024x1024 px` o `800x800 px`, calidad JPEG `75-85%`) antes de renderizarse en listas o enviarse por red.
   - Usar `cacheWidth` y `cacheHeight` al renderizar miniaturas en listas de historial para evitar desbordamientos de memoria (`OutOfMemoryError`).

---

## Artículo V. Resiliencia en Campo y Baja Conectividad (Offline-First & Field UX)

1. **Tolerancia a Señal Nula o Intermitente (2G/3G/Sin Red):**
   - Ninguna acción del usuario en el parral puede perderse por falta de internet. Si no hay conexión o la petición supera el tiempo límite (*timeout*), la foto comprimida y sus metadatos deben guardarse localmente en estado `Pendiente de Envío (OfflineQueued)` para sincronización posterior.
   - La interfaz debe mostrar en todo momento y sin ambigüedad si la app está operando **En línea**, **Sin conexión (Guardado local)** o **Sincronizando**.
2. **Ergonomía Visual y Táctil para el Campo:**
   - **Legibilidad bajo Luz Solar Directa:** Contraste mínimo equivalente a WCAG AAA en textos críticos y estados de diagnóstico (Sana vs. Enferma). Evitar textos grises claros sobre fondos blancos o modos oscuros de bajo contraste.
   - **Operación con Una Sola Mano:** Áreas táctiles mínimas de `48x48 dp` (recomendado `56x56 dp` en acciones primarias como "Tomar Foto" o "Reintentar"), pensadas para usuarios de pie en el terreno, posiblemente con guantes o movimiento.
   - **Apoyo Visual sobre Texto:** Cada diagnóstico o instrucción de captura debe apoyarse en iconografía clara, indicadores semafóricos (Verde = Hoja Sana, Ámbar = Dudosa/Mala captura, Rojo = Enfermedad detectada) y lenguaje sencillo.

---

## Artículo VI. Reglas de Testing, Calidad y Control de Versiones

1. **Estándares de Verificación y Testing:**
   - **Cero Warnings de Análisis:** Ningún cambio se considera válido si `flutter analyze` reporta errores o advertencias.
   - **Pruebas de Dominio y Estado:** Todo modelo de diagnóstico, serialización JSON y máquina de estados (incluyendo el paso a modo offline y recuperación de errores) debe contar con pruebas unitarias en `test/`.
   - **Pruebas de Interfaz (Widget Tests):** Las pantallas principales (Captura, Resultado de Diagnóstico, Historial Offline) deben contar con Widget Tests que verifiquen que la UI responde correctamente usando repositorios Mock.
2. **Minimalismo de Dependencias:**
   - No se añadirán paquetes externos a `pubspec.yaml` para tareas triviales que Dart o Flutter resuelvan nativamente, manteniendo el tamaño del APK al mínimo posible.
3. **Seguridad en Git:**
   - Cumplimiento obligatorio del protocolo definido en `git.md`: trabajar exclusivamente en las ramas de frontend (`apps` o derivadas), con prohibición absoluta de `push` o `pull` sin confirmación explícita de ramas origen/destino y bloqueo preventivo ante `production`, `main` o `master`.
