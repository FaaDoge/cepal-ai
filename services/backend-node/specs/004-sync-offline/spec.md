# Especificación 004-sync-offline — Sincronización Offline-First por Lotes e Idempotencia

- **Estado:** implementado
- **Fecha:** 2026-11-28
- **Cobertura:** Épica 5 (PB-29, PB-30, PB-31, PB-32, PB-33, PB-34, PB-35, PB-36 / HU-22 a HU-29)

---

## 1. Contexto y Objetivo
Los agricultores operan en zonas rurales donde la conexión móvil se pierde durante horas o jornadas completas. Mientras están desconectados, registran en su dispositivo nuevas zonas/lotes, turnos de riego (o cambios de estado de riego) y evaluaciones fitosanitarias. Al recuperar conectividad, el cliente necesita reconciliar todos sus registros pendientes con el servidor central de forma rápida, segura, sin duplicar registros ante microcortes de red y sin que un elemento defectuoso dentro de un lote provoque la pérdida del resto de la información capturada en campo.
El objetivo de esta especificación es definir el protocolo de sincronización por lotes (`batch sync`) y reconciliación de estado entre el cliente offline-first y el backend.

---

## 2. Usuarios
- **Agricultor / Aplicación Cliente Offline-First:** Usuario autenticado cuyo dispositivo acumula operaciones creadas sin conexión y las sincroniza con el servidor al detectar conectividad disponible.

---

## 3. Definiciones
- **Lote de Sincronización (`SyncBatch`):** Conjunto agrupado de registros creados o actualizados fuera de línea (zonas/lotes, turnos de riego y evaluaciones fitosanitarias) enviados en una sola solicitud al servidor.
- **Resultado por Ítem (`SyncItemResult`):** Respuesta individual para cada elemento del lote que indica su identificador de cliente (`clientId`), su identificador definitivo en servidor (`serverId`), el estado de procesamiento (`created`, `idempotent_already_synced`, `updated` o `failed`) y el detalle de error en caso de fallo.
- **Éxito Parcial Seguro (Tolerancia a Fallos por Ítem):** Garantía por la cual, si un lote de 10 registros contiene 9 válidos y 1 con datos inválidos, los 9 válidos se persisten y confirman con éxito mientras que el registro fallido se informa individualmente para que el cliente no lo pierda ni tenga que reenviar desde cero los 9 ya guardados.
- **Verificación de Pendientes (`Pre-Sync Check`):** Consulta mediante la cual el cliente envía una lista de `clientId` candidatos y el servidor le informa cuáles ya fueron sincronizados previamente y cuáles siguen pendientes de envío.

---

## 4. Historias de Usuario

- **HU-22 (Identificar registros pendientes de sincronización - PB-29):** Como agricultor/cliente offline, quiero consultar al servidor qué identificadores de cliente (`clientId`) de mi cola local aún no están registrados en el servidor para enviar únicamente los registros verdaderamente pendientes.
- **HU-23 (Sincronizar turnos de riego creados offline en lote - PB-30):** Como agricultor, quiero enviar en una sola operación por lotes todos los turnos de riego y cambios de estado registrados sin conexión para actualizar mi historial hídrico al recuperar señal.
- **HU-24 (Sincronizar evaluaciones fitosanitarias offline en lote - PB-31):** Como agricultor, quiero enviar por lotes todas las evaluaciones fitosanitarias capturadas en campo sin internet para respaldarlas en el historial central.
- **HU-25 (Sincronizar zonas y lotes creados offline - PB-32):** Como agricultor, quiero que si creé un nuevo cuartel o lote sin conexión y luego le asocié riegos o evaluaciones offline, el lote de sincronización procese primero las zonas/lotes y luego sus registros dependientes sin errores de referencia.
- **HU-26 (Prevenir duplicados por `clientId` en reintentos de red - PB-33):** Como agricultor, quiero que si la conexión se corta a mitad de una sincronización y mi dispositivo reenvía el mismo lote, el servidor detecte los `clientId` ya guardados y no duplique ningún riego ni diagnóstico.
- **HU-27 (Manejar errores por ítem sin pérdida de datos - PB-34):** Como agricultor, quiero que si un registro dentro de un lote de sincronización tiene un error de validación o referencia, el servidor guarde todos los demás registros válidos del lote y me devuelva el detalle exacto del ítem rechazado sin perder mis datos.
- **HU-28 (Obtener confirmación detallada de sincronización - PB-35):** Como agricultor, quiero recibir un resumen claro de la sincronización (cantidad de creados, ya sincronizados previamente y fallidos, con mapeo `clientId -> serverId`) para que la aplicación marque como sincronizados los registros exitosos.
- **HU-29 (Descargar estado consolidado tras sincronizar - PB-36):** Como agricultor, quiero poder consultar el estado actualizado de mis zonas, riegos y evaluaciones modificados desde una marca de tiempo (`since`) para mantener mi dispositivo alineado con el servidor.

---

## 5. Requisitos Funcionales (Notación EARS)

### Identificación de Pendientes y Orden de Sincronización (PB-29, PB-32)
- **RF-01:** CUANDO el cliente autenticado envía una lista de identificadores de cliente (`clientIds`) al servicio de verificación de estado de sincronización, EL SISTEMA DEBE retornar cuáles de esos `clientId` ya existen en la cuenta del agricultor (con su respectivo `serverId`) y cuáles están pendientes de sincronizar.
- **RF-02:** CUANDO el cliente autenticado envía un lote de sincronización (`SyncBatch`) que contiene zonas/cuarteles, lotes, turnos de riego y evaluaciones fitosanitarias, EL SISTEMA DEBE procesarlos en orden jerárquico de dependencia: primero zonas/cuarteles, segundo lotes, tercero turnos de riego y cuarto evaluaciones fitosanitarias.
- **RF-03:** SI un turno de riego o evaluación fitosanitaria dentro del lote referencia una zona o lote mediante su `clientId` (creado en el mismo lote offline), ENTONCES EL SISTEMA DEBE resolver automáticamente dicha referencia hacia el `serverId` correspondiente de la zona o lote del agricultor.

### Procesamiento por Lotes, Idempotencia y Tolerancia a Fallos (PB-30, PB-31, PB-33, PB-34, PB-35)
- **RF-04:** MIENTRAS se procesa cada ítem individual dentro de un lote de sincronización, EL SISTEMA DEBE verificar si su `(userId, clientId)` ya existe en la base de datos.
- **RF-05:** SI un ítem del lote posee un `clientId` que ya fue sincronizado previamente para ese agricultor:
  - En el caso de zonas, lotes o evaluaciones fitosanitarias, EL SISTEMA DEBE marcarlo como `idempotent_already_synced` y devolver su `serverId` existente sin duplicar.
  - En el caso de un turno de riego existente que aún no estaba `Finalizado` y cuyo payload en el lote reporta un estado más avanzado (ej. pasó de `Activo` a `Finalizado` offline), EL SISTEMA DEBE aplicar la transición válida y marcarlo como `updated`; si ya estaba en el mismo estado o `Finalizado` con los mismos datos, DEBE marcarlo como `idempotent_already_synced`.
- **RF-06:** SI un ítem individual dentro del lote de sincronización falla por validación de negocio o referencia inexistente, ENTONCES EL SISTEMA DEBE aislar el fallo de ese ítem registrando su `clientId`, estado `failed` y mensaje de error en español, y CONTINUAR procesando y persistiendo el resto de los ítems válidos del lote.
- **RF-07:** CUANDO finaliza el procesamiento del lote de sincronización, EL SISTEMA DEBE retornar un reporte estructurado con contadores totales (`totalReceived`, `createdCount`, `updatedCount`, `alreadySyncedCount`, `failedCount`) y la lista detallada de resultados por cada `clientId`.

### Reconciliación y Descarga Incremental (PB-36)
- **RF-08:** CUANDO el agricultor solicita el estado consolidado para sincronización descendente (opcionalmente filtrando por parámetro `since` en formato UTC `ISO 8601`), EL SISTEMA DEBE retornar las zonas, lotes, turnos de riego y evaluaciones fitosanitarias propios del agricultor creados o actualizados a partir de dicha fecha.

---

## 6. Requisitos No Funcionales
- **RNF-01 (Cero Pérdida de Datos en Lotes Mixtos):** Un error en un elemento individual nunca debe descartar silenciosamente otros registros válidos enviados en la misma solicitud, y la respuesta debe dar certeza al cliente sobre qué borrar de su cola pendiente y qué conservar para corrección.
- **RNF-02 (Límite de Tamaño de Lote):** Cada solicitud de sincronización por lotes debe aceptar hasta al menos 200 registros combinados por petición y procesarlos en menos de 2 segundos en condiciones normales.
- **RNF-03 (Auditoría de Sincronización):** Se debe registrar mediante logging estructurado (Pino) cada operación de sincronización por lotes indicando `userId`, cantidad de ítems procesados, éxitos e ítems fallidos.

---

## 7. Casos Límite
- **Creación offline encadenada (Zona nueva + Riego nuevo en esa zona dentro del mismo batch):** El agricultor crea `"Cuartel Oeste"` sin internet (solo tiene `zoneClientId`) y acto seguido registra un riego en ese cuartel. Al sincronizar el lote conjunto, el backend crea `"Cuartel Oeste"` (y su lote por defecto), obtiene sus UUIDs de servidor y vincula el riego en la misma pasada sin requerir dos viajes de red.
- **Lote vacío:** Si el cliente envía un `SyncBatch` con listas vacías (`zones: []`, `irrigations: []`, `phytosanitary: []`), el sistema responde `200 OK` con contadores en `0` sin error.
- **Reintento completo tras caída de red:** Si el cliente envía un lote de 20 elementos, el servidor los guarda todos pero la respuesta HTTP se pierde por caída de señal en el túnel rural, cuando el cliente reenvía los mismos 20 elementos recibe los 20 con estado `idempotent_already_synced` y sus `serverId`, logrando convergencia limpia.

---

## 8. Fuera de Alcance
- Resolución de conflictos multi-dispositivo concurrentes con CRDTs complejos sobre el mismo turno de riego simultáneo (se asume un agricultor propietario operando principalmente desde su dispositivo de campo, con prioridad a la máquina de estados monotónica: `Programado -> Activo -> Finalizado`).
- Sincronización en tiempo real vía WebSockets (se utiliza protocolo HTTP REST pull/push resiliente a conexiones rurales lentas).

---

## 9. Criterios de Finalización
- Especificados los flujos de verificación previa (`check`), carga por lotes (`push/batch`) con resolución jerárquica y descarga incremental (`pull`).
- Garantizada la idempotencia por `clientId` y el aislamiento de fallos por ítem para evitar pérdida de datos.

---

## 10. Dudas Abiertas
- `[NECESITA ACLARACIÓN]` **Persistencia de bitácora de lotes sincronizados (`SyncLog`):** ¿Se desea guardar una tabla opcional `SyncLog` en base de datos para auditar el historial de sincronizaciones del agricultor, o basta con el log estructurado en Pino y el estado en las tablas de dominio (`Zone`, `Lot`, `IrrigationShift`, `PhytosanitaryEvaluation`)? (Por simplicidad del MVP, el plan prioriza las tablas de dominio + logs estructurados Pino, manteniendo la opción abierta).
