# Especificación 001-auth-y-zonas — Autenticación, Seguridad y Gestión de Zonas de Cultivo

- **Estado:** implementado
- **Fecha:** 2026-11-28
- **Cobertura:** Épica 1 (PB-01, PB-02, PB-03, PB-05) y Épica 2 (PB-06, PB-07, PB-10)

---

## 1. Contexto y Objetivo
Los viticultores gestionan viñedos en áreas rurales con conectividad intermitente o nula. Carecen de un sistema digital unificado para estructurar sus parrales y proteger la información operativa de sus parcelas.
El objetivo de esta especificación es definir los requisitos del sistema para autenticar agricultores, garantizar el aislamiento estricto de sus datos de cultivo y permitir la creación y consulta de zonas, cuarteles y lotes, habilitando la operación offline-first mediante sincronización idempotente.

---

## 2. Usuarios
- **Agricultor / Productor Vitivinícola:** Usuario principal que opera en campo, crea su cuenta, administra sus parrales/cuarteles y requiere acceso continuo aun con sesiones prolongadas fuera de línea.

---

## 3. Definiciones
- **Zona / Cuartel:** Nivel principal de delimitación agronómica de los parrales del agricultor (ej. "Cuartel Norte", "Cuartel Sur"), asociado opcionalmente a un sector o variedad de uva.
- **Lote:** Subdivisión operativa dentro de una zona o cuartel que representa la unidad territorial mínima donde se ejecutan y registran turnos de riego y evaluaciones fitosanitarias.
- **Identificador de Cliente (`clientId`):** Identificador universal generado en el dispositivo del cliente para asegurar idempotencia en creaciones realizadas sin conexión a Internet.
- **Sesión Prolongada:** Credencial de acceso de vigencia extendida (7 a 30 días) para prevenir el bloqueo de usuarios sin conectividad en campo.

---

## 4. Historias de Usuario

- **HU-01 (Registro de agricultores - PB-01):** Como agricultor, quiero registrar mi cuenta con correo electrónico y contraseña para acceder de inmediato al sistema y gestionar mis parrales sin requerir confirmaciones externas en campo.
- **HU-02 (Inicio de sesión seguro - PB-02):** Como agricultor registrado, quiero iniciar sesión con mis credenciales para obtener una sesión prolongada y segura que me permita operar sin interrupciones.
- **HU-03 (Cierre de sesión - PB-03):** Como agricultor, quiero cerrar mi sesión activa en el dispositivo para evitar accesos no autorizados a mis datos cuando termine mi jornada.
- **HU-04 (Protección de datos y aislamiento - PB-05):** Como agricultor, quiero que mis zonas, cuarteles y lotes solo sean accesibles por mí para garantizar la privacidad y confidencialidad de mi producción.
- **HU-05 (Registro de zonas y cuarteles - PB-06):** Como agricultor, quiero registrar zonas/cuarteles y sus lotes correspondientes, asignando identificadores de cliente, para dar de alta mis áreas de cultivo incluso en modo fuera de línea.
- **HU-06 (Consulta de zonas de cultivo - PB-07):** Como agricultor, quiero consultar mis zonas y lotes registrados para visualizar la distribución de mis parrales en cualquier momento.
- **HU-07 (Asociación para riegos y fitosanitarios - PB-10):** Como agricultor, quiero que cada cuartel y lote quede preparado como anclaje referencial para asociar futuros turnos de riego y evaluaciones fitosanitarias.

---

## 5. Requisitos Funcionales (Notación EARS)

### Autenticación y Cierre de Sesión (Épica 1)
- **RF-01:** CUANDO el usuario solicita el registro con un correo electrónico válido, una contraseña de al menos 8 caracteres y opcionalmente su nombre, EL SISTEMA DEBE crear la cuenta de usuario, normalizar el correo electrónico a minúsculas, almacenar la contraseña mediante cifrado unidireccional seguro y retornar inmediatamente una sesión activa sin requerir verificación por correo ni mensaje de texto.
- **RF-02:** SI el correo electrónico ingresado en el registro ya pertenece a un usuario existente, ENTONCES EL SISTEMA DEBE rechazar la solicitud e informar un mensaje de conflicto en español sin revelar información sensible.
- **RF-03:** SI los datos de registro incumplen con el formato de correo o la longitud mínima de contraseña (8 caracteres), ENTONCES EL SISTEMA DEBE rechazar la solicitud e indicar las reglas incumplidas en español.
- **RF-04:** CUANDO el usuario solicita inicio de sesión con correo y contraseña correctos, EL SISTEMA DEBE validar las credenciales y emitir una credencial de acceso válida por un periodo configurable de 7 a 30 días.
- **RF-05:** SI el correo no existe o la contraseña no coincide durante el inicio de sesión, ENTONCES EL SISTEMA DEBE rechazar el acceso con un mensaje genérico de credenciales inválidas en español.
- **RF-06:** CUANDO un usuario con sesión activa solicita el cierre de sesión, EL SISTEMA DEBE confirmar la finalización de la sesión para que el cliente descarte sus credenciales locales.

### Protección y Aislamiento de Datos (Épica 1)
- **RF-07:** MIENTRAS se procesa cualquier solicitud de lectura, creación o asociación de zonas, cuarteles o lotes, EL SISTEMA DEBE requerir una credencial de sesión válida.
- **RF-08:** SI una solicitud carece de credencial de sesión o esta es inválida o ha expirado, ENTONCES EL SISTEMA DEBE denegar el acceso indicando que la solicitud no está autorizada.
- **RF-09:** SI un usuario autenticado intenta consultar o referenciar una zona, cuartel o lote que pertenece a otro agricultor, ENTONCES EL SISTEMA DEBE responder indicando que el recurso no fue encontrado, sin confirmar su existencia en el sistema.

### Gestión de Zonas, Cuarteles y Lotes (Épica 2)
- **RF-10:** CUANDO el agricultor autenticado registra una nueva zona/cuartel con un nombre identificador obligatorio, variedad/sector opcional y un identificador de cliente (`clientId`), EL SISTEMA DEBE persistir la zona asignándole pertenencia exclusiva al agricultor solicitante.
- **RF-11:** SI se registra una zona/cuartel sin especificar lotes internos, ENTONCES EL SISTEMA DEBE asociar al menos un lote operativo por defecto o habilitar la referencia directa al cuartel para no bloquear el flujo de trabajo.
- **RF-12:** SI una solicitud de creación de zona o lote contiene un `clientId` que ya fue registrado previamente para ese agricultor, ENTONCES EL SISTEMA DEBE responder de manera idempotente devolviendo el registro preexistente sin generar duplicados.
- **RF-13:** SI el agricultor intenta registrar una zona con un nombre idéntico al de otra zona activa propia, ENTONCES EL SISTEMA DEBE rechazar la solicitud e informar el conflicto de duplicidad de nombre.
- **RF-14:** CUANDO el agricultor solicita el listado de sus zonas de cultivo, EL SISTEMA DEBE retornar exclusivamente las zonas y lotes pertenecientes a su identidad, incluyendo su identificador de cliente, nombre, variedad y sectores asociados.
- **RF-15:** CUANDO el agricultor solicita el detalle de una zona específica por su identificador, EL SISTEMA DEBE verificar la propiedad y retornar la estructura completa de la zona junto con sus lotes hijos.
- **RF-16:** EL SISTEMA DEBE garantizar que cada lote registrado mantenga un identificador inmutable apto para vincularse posteriormente a registros de riego y evaluaciones de diagnóstico fitosanitario.

---

## 6. Requisitos No Funcionales
- **RNF-01 (Seguridad de credenciales):** Las contraseñas en reposo deben transformarse mediante funciones criptográficas de derivación de claves con sal (salt). Ningún texto plano de contraseña debe ser expuesto ni registrado en bitácoras.
- **RNF-02 (Trazabilidad y Lenguaje):** Todos los mensajes de respuesta al cliente, descripciones de error y validaciones deben emitirse en idioma español.
- **RNF-03 (Idempotencia en Sincronización):** Las operaciones de creación respaldadas por identificador de cliente deben garantizar que reintentos múltiples por cortes de conexión produzcan el mismo estado que una única ejecución exitosa.
- **RNF-04 (Rendimiento):** Las operaciones de consulta y validación de zonas y lotes deben responder en menos de 200 ms en condiciones normales de carga para el MVP.

---

## 7. Casos Límite
- **Conexión intermitente durante el registro:** Si el cliente pierde la conexión inmediatamente después del envío pero el servidor procesó el alta, reintentar con el mismo correo debe informar conflicto para que el cliente pase al inicio de sesión.
- **Múltiples reintentos de creación de cuartel offline:** Si el cliente envía tres veces el mismo lote de sincronización con el mismo `clientId` por inestabilidad de red, solo se registra un cuartel y las llamadas posteriores retornan éxito idempotente.
- **Espacios en blanco y mayúsculas en nombres y correos:** Correos deben normalizarse a minúsculas y sin espacios laterales. Nombres de cuartel deben limpiarse de espacios redundantes para validar duplicados con precisión.
- **Cuarteles sin lotes definidos:** Si un agricultor en campo no tiene tiempo de desglosar lotes y solo da de alta "Cuartel Sur", el sistema garantiza que los futuros riegos puedan imputarse a ese cuartel sin error.

---

## 8. Fuera de Alcance
- Verificación de cuenta vía correo electrónico o SMS con códigos OTP.
- Recuperación automatizada de contraseña por enlace de correo ("Olvidé mi contraseña").
- Edición avanzada de polígonos geográficos o delimitaciones GIS de zonas de cultivo.
- Eliminación y borrado físico de zonas o cuarteles en esta versión.
- Lista negra o tabla persistente en base de datos para revocación de credenciales en el servidor durante el cierre de sesión.

---

## 9. Criterios de Finalización
- La especificación describe de manera verificable el comportamiento de registro, inicio de sesión, protección de datos y gestión de zonas/lotes.
- Todos los requisitos funcionales están expresados bajo notación EARS y cubren casos de éxito y de excepción.
- Los requisitos no contienen referencias a librerías, archivos ni detalles de implementación de código.
- Aprobación explícita por parte del responsable técnico antes de avanzar al plan de trabajo técnico (`plan.md`).

---

## 10. Dudas Abiertas
- `[NECESITA ACLARACIÓN]` **Revocación de tokens en servidor tras Logout:** Para el MVP el logout es stateless (el cliente descarta el token). ¿Se requerirá en una fase posterior una tabla de revocación o lista negra de tokens para invalidarlos de inmediato en el servidor antes de su fecha de expiración natural?
- `[NECESITA ACLARACIÓN]` **Desactivación lógica de cuarteles (`is_active`):** En este MVP no se contempla borrado. Si un agricultor deja de cultivar un cuartel, ¿se añadirá un endpoint de archivado/desactivación lógica en una siguiente iteración para que deje de aparecer en los selectores de riego?
