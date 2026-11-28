# Especificación 002-riegos — Gestión de Turnos e Historial de Riego

- **Estado:** implementado
- **Fecha:** 2026-11-28
- **Cobertura:** Épica 3 (PB-11, PB-13, PB-14, PB-15, PB-16, PB-18, PB-19 / HU-08 a HU-14)

---

## 1. Contexto y Objetivo
Los viticultores realizan el control de riego de sus parrales en condiciones rurales donde la programación, ejecución, pausas por cortes eléctricos o de agua y la medición de lámina aplicada (en milímetros) suelen anotarse en papel o perderse.
El objetivo de esta especificación es definir la gestión integral del ciclo de vida de los turnos de riego asociados a un cuartel y lote del agricultor, permitiendo crear, iniciar, pausar, reanudar y finalizar turnos, registrar la lámina de agua en milímetros (`mm`), consultar el estado operativo actual (`Programado`, `Activo`, `En pausa`) y preservar un historial inmutable de riegos finalizados con soporte offline-first.

---

## 2. Usuarios
- **Agricultor / Encargado de Riego:** Usuario autenticado que programa turnos de riego, controla su ejecución en campo (inicio, pausa, finalización), registra la lámina de agua aplicada en milímetros y consulta el historial hídrico de sus cuarteles y lotes.

---

## 3. Definiciones
- **Turno de Riego:** Evento operativo de aplicación de agua vinculado a una zona/cuartel y lote específicos del agricultor.
- **Estado del Turno:** Situación operativa del turno, que puede ser:
  - `Programado`: Turno creado pendiente de iniciar.
  - `Activo`: Turno de riego en ejecución actual.
  - `En pausa`: Turno temporalmente suspendido tras haber sido iniciado.
  - `Finalizado`: Turno concluido cuyo registro pasa a formar parte inmutable del historial.
- **Lámina de Riego (`waterDepthMm`):** Cantidad de agua aplicada al lote expresada en milímetros (`mm`), equivalente a litros por metro cuadrado.
- **Inmutabilidad Histórica:** Regla de dominio por la cual todo turno en estado `Finalizado` no puede ser sobrescrito, alterado en sus valores fundamentales ni eliminado, garantizando trazabilidad agronómica.

---

## 4. Historias de Usuario

- **HU-08 (Crear turno de riego - PB-11):** Como agricultor, quiero crear un turno de riego asociado a un cuartel y lote (con identificador de cliente) para programar o registrar una operación de riego incluso sin conexión.
- **HU-09 (Iniciar turno de riego - PB-13):** Como agricultor, quiero iniciar un turno de riego programado (o reanudar uno en pausa) registrando la marca de tiempo de inicio para llevar el control exacto del riego en curso.
- **HU-10 (Pausar turno de riego - PB-14):** Como agricultor, quiero pausar un turno de riego que está activo para reflejar interrupciones operativas en campo sin perder el progreso del turno.
- **HU-11 (Finalizar turno de riego - PB-15):** Como agricultor, quiero finalizar un turno de riego activo o en pausa registrando su fecha/hora de cierre para consolidarlo de manera permanente en el historial del lote.
- **HU-12 (Registrar lámina de riego en mm - PB-16):** Como agricultor, quiero registrar la lámina de agua aplicada en milímetros (`mm`) al crear o finalizar el turno para cuantificar el aporte hídrico de cada cuartel y lote.
- **HU-13 (Consultar estado actual de riegos - PB-18):** Como agricultor, quiero consultar mis turnos de riego vigentes (`Activo`, `Programado`, `En pausa`) para saber qué sectores del viñedo se están regando o están pendientes.
- **HU-14 (Consultar historial inmutable de riegos - PB-19):** Como agricultor, quiero consultar el historial de turnos finalizados filtrando por cuartel o lote, teniendo la certeza de que ningún nuevo turno sobrescribe los registros históricos previos.

---

## 5. Requisitos Funcionales (Notación EARS)

### Creación e Idempotencia de Turnos (PB-11, PB-16)
- **RF-01:** CUANDO el agricultor autenticado solicita crear un turno de riego indicando un identificador de cliente (`clientId`), una zona/cuartel propia, un lote válido de dicha zona, fecha/hora programada o de inicio y opcionalmente la lámina estimada/aplicada en milímetros (`mm`), EL SISTEMA DEBE registrar el turno con pertenencia exclusiva al agricultor.
- **RF-02:** SI el agricultor crea un turno sin especificar estado inicial o con fecha programada futura, ENTONCES EL SISTEMA DEBE asignarle el estado `Programado`.
- **RF-03:** SI el agricultor recibe o sincroniza una solicitud de creación de turno cuyo `clientId` ya existe para su cuenta, ENTONCES EL SISTEMA DEBE responder de forma idempotente devolviendo el turno existente sin duplicar registros.
- **RF-04:** SI la zona/cuartel o el lote indicados no existen o pertenecen a otro agricultor, ENTONCES EL SISTEMA DEBE rechazar la operación informando que el recurso no fue encontrado (`404`).

### Transiciones de Estado del Turno: Iniciar, Pausar y Finalizar (PB-13, PB-14, PB-15, PB-16)
- **RF-05:** CUANDO el agricultor solicita iniciar un turno propio que se encuentra en estado `Programado` o `En pausa`, EL SISTEMA DEBE cambiar su estado a `Activo` y registrar la fecha y hora de inicio real (si no estaba previamente establecida).
- **RF-06:** CUANDO el agricultor solicita pausar un turno propio que se encuentra en estado `Activo`, EL SISTEMA DEBE cambiar su estado a `En pausa` y registrar la marca de tiempo del evento de pausa.
- **RF-07:** SI el agricultor intenta pausar un turno que se encuentra en estado `Programado` o `Finalizado`, ENTONCES EL SISTEMA DEBE rechazar la transición e informar en español que solo se puede pausar un riego activo.
- **RF-08:** CUANDO el agricultor solicita finalizar un turno propio que se encuentra en estado `Activo` o `En pausa`, proporcionando la lámina de agua aplicada en milímetros (`mm` > 0) si no fue provista antes, EL SISTEMA DEBE cambiar su estado a `Finalizado` y registrar la fecha/hora de finalización.
- **RF-09:** SI al finalizar un turno de riego no se cuenta con un valor de lámina en milímetros (`mm`) mayor a cero (ni en la creación ni en el cierre), ENTONCES EL SISTEMA DEBE rechazar la finalización solicitando el registro de la lámina aplicada en milímetros.
- **RF-10:** SI el valor de lámina de riego en milímetros (`mm`) enviado en cualquier operación es negativo o igual a cero, ENTONCES EL SISTEMA DEBE rechazar la solicitud con un mensaje de validación en español.

### Inmutabilidad Histórica y Consultas (PB-18, PB-19)
- **RF-11:** MIENTRAS un turno de riego se encuentre en estado `Finalizado`, EL SISTEMA DEBE bloquear cualquier transición de estado ulterior (iniciar, pausar, volver a finalizar) o modificación de sus datos históricos, rechazando el intento con un error de conflicto de inmutabilidad en español.
- **RF-12:** CUANDO se registra o finaliza un nuevo turno de riego en un cuartel y lote que ya posee turnos anteriores, EL SISTEMA DEBE agregar el nuevo registro como una entrada independiente sin sobrescribir ni alterar los turnos históricos previos del lote.
- **RF-13:** CUANDO el agricultor consulta el panel o listado de estado actual de riegos, EL SISTEMA DEBE retornar los turnos propios que se encuentren en estado `Activo`, `En pausa` o `Programado`, incluyendo los datos del cuartel y lote asociados.
- **RF-14:** CUANDO el agricultor consulta el historial de riegos (con filtro opcional por zona/cuartel, lote o rango de fechas), EL SISTEMA DEBE retornar los turnos propios ordenados cronológicamente de más reciente a más antiguo, exponiendo estado, lámina en `mm`, marcas de tiempo en UTC y zona horaria registrada.

---

## 6. Requisitos No Funcionales
- **RNF-01 (Preservación de Zonas Horarias):** Todas las marcas de tiempo (`scheduledAt`, `startedAt`, `pausedAt`, `completedAt`) deben almacenarse en UTC (`ISO 8601`) acompañadas del identificador o desfase de zona horaria del cliente (`timezoneOffset` o IANA timezone) para reconstruir la hora agrícola local exacta.
- **RNF-02 (Integridad de Auditoría):** Ningún endpoint del sistema permitirá el borrado físico (`DELETE`) de turnos de riego finalizados.
- **RNF-03 (Mensajes en Español):** Toda respuesta de validación y error de máquina de estados debe emitirse en español claro para el agricultor.

---

## 7. Casos Límite
- **Riego creado y finalizado offline en un solo lote de sincronización:** Un agricultor en campo sin señal puede crear, iniciar y finalizar un riego antes de recuperar internet. El sistema debe permitir registrar directamente un turno ya `Finalizado` (con `startedAt`, `completedAt` >= `startedAt` y `waterDepthMm` > 0) durante la creación/sincronización sin obligar a hacer 3 llamadas HTTP separadas si el ciclo ya concluyó en campo.
- **Marcas de tiempo incoherentes:** Si la fecha/hora de finalización (`completedAt`) es anterior a la fecha/hora de inicio (`startedAt`), el sistema debe rechazar la solicitud indicando incoherencia temporal.
- **Doble clic en "Finalizar riego":** Si el cliente envía dos veces la petición de finalizar con los mismos datos sobre un turno recién finalizado (o vía sincronización idempotente), se debe manejar con seguridad sin corromper el registro.

---

## 8. Fuera de Alcance
- Integración directa con electroválvulas, sensores IoT o caudalímetros físicos.
- Cálculo automático de evapotranspiración o recomendaciones de riego por IA.
- Eliminación o edición retroactiva de riegos ya finalizados.

---

## 9. Criterios de Finalización
- Máquina de estados de turnos (`Programado` -> `Activo` <-> `En pausa` -> `Finalizado`) completamente especificada y verificable.
- Regla de preservación e inmutabilidad de historial cubierta sin ambigüedades.
- Soporte para registro directo de riegos completados offline con `clientId`.

---

## 10. Dudas Abiertas
- `[NECESITA ACLARACIÓN]` **Múltiples turnos activos simultáneos en el mismo lote:** ¿Se permite que un mismo lote tenga dos turnos en estado `Activo` al mismo tiempo, o al iniciar un turno en un lote se debe advertir/impedir si ya hay otro `Activo` en ese mismo lote? (Por defecto en el MVP se permite para no bloquear cargas offline desfasadas, pero se puede restringir si el negocio lo requiere).
