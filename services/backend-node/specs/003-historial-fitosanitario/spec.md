# Especificación 003-historial-fitosanitario — Almacenamiento y Consulta de Evaluaciones Fitosanitarias

- **Estado:** implementado
- **Fecha:** 2026-11-28
- **Cobertura:** Épica 4 (PB-20, PB-21, PB-22, PB-23, PB-24, PB-25, PB-28 / HU-15 a HU-21)

---

## 1. Contexto y Objetivo
Durante las inspecciones de campo en los parrales, el módulo externo de diagnóstico por Inteligencia Artificial (o escáner móvil offline) analiza imágenes de hojas/racimos y emite un dictamen fitosanitario. Sin un repositorio centralizado e inmutable en el backend, estas evaluaciones quedan dispersas en el dispositivo y el agricultor no puede seguir la evolución sanitaria por cuartel y lote a lo largo del tiempo.
El objetivo de esta especificación es definir la recepción, validación, almacenamiento inmutable y consulta del historial de evaluaciones fitosanitarias asociadas a una zona/cuartel y lote del agricultor. **El backend NO ejecuta modelos de IA ni procesa imágenes para inferencia**; su responsabilidad es ingerir, validar y resguardar los resultados estructurados del diagnóstico con soporte idempotente para sincronización offline.

---

## 2. Usuarios
- **Agricultor / Encargado Fitosanitario:** Usuario autenticado que registra (directamente o vía sincronización del módulo diagnosticador) las evaluaciones fitosanitarias de sus cuarteles y lotes y consulta el historial y dictámenes para tomar decisiones de manejo en el viñedo.

---

## 3. Definiciones
- **Evaluación Fitosanitaria:** Registro histórico e inmutable que documenta el resultado de un diagnóstico sobre una planta o sector perteneciente a un cuartel y lote.
- **Enfermedad o Condición (`diseaseName`):** Nombre de la patología, plaga o estado detectado por el módulo de diagnóstico (ej. `"Oídio"`, `"Mildiu"`, `"Botrytis"`, `"Arañita roja"`, `"Hoja sana"`).
- **Porcentaje de Confianza (`confidencePct`):** Valor numérico entre `0` y `100` que representa la certeza reportada por el motor de diagnóstico IA sobre la enfermedad o condición identificada.
- **Nivel de Riesgo (`riskLevel`):** Clasificación de severidad agronómica del hallazgo (`Bajo`, `Medio`, `Alto`, `Crítico` / `Sano`).
- **Dictamen / Recomendación (`verdict`):** Resumen descriptivo o dictamen técnico emitido por el diagnosticador asociado al hallazgo.

---

## 4. Historias de Usuario

- **HU-15 (Almacenar resultado de evaluación fitosanitaria - PB-20):** Como agricultor, quiero guardar en el sistema el resultado generado por el módulo diagnosticador IA (con identificador de cliente) para conservar el respaldo centralizado de cada inspección realizada en campo.
- **HU-16 (Asociar evaluación a zona/cuartel y lote - PB-21):** Como agricultor, quiero que cada evaluación fitosanitaria quede vinculada obligatoriamente a un cuartel y lote de mi propiedad para localizar con exactitud los focos de infección.
- **HU-17 (Registrar enfermedad o condición detectada - PB-22):** Como agricultor, quiero almacenar el nombre de la enfermedad o condición fitosanitaria detectada para identificar qué patología afecta al parral.
- **HU-18 (Registrar porcentaje de confianza del diagnóstico - PB-23):** Como agricultor, quiero almacenar el porcentaje de confianza (`0` a `100%`) entregado por el módulo de IA para conocer la fiabilidad del diagnóstico.
- **HU-19 (Registrar nivel de riesgo fitosanitario - PB-24):** Como agricultor, quiero almacenar el nivel de riesgo (`Bajo`, `Medio`, `Alto`, `Crítico`) de la evaluación para priorizar tratamientos en los lotes más comprometidos.
- **HU-20 (Registrar fecha y hora exacta de la evaluación - PB-25):** Como agricultor, quiero que se guarde la fecha y hora exacta en que se tomó la evaluación en campo (incluso si se sincronizó horas después) para mantener una línea de tiempo real.
- **HU-21 (Consultar historial y dictamen fitosanitario - PB-28):** Como agricultor, quiero consultar el historial de evaluaciones fitosanitarias y sus dictámenes filtrando por cuartel, lote o nivel de riesgo para analizar la evolución sanitaria de mis cultivos.

---

## 5. Requisitos Funcionales (Notación EARS)

### Recepción, Validación e Idempotencia de Evaluaciones (PB-20 a PB-25)
- **RF-01:** CUANDO el agricultor autenticado solicita registrar una evaluación fitosanitaria enviando identificador de cliente (`clientId`), zona/cuartel (`zoneId`), lote (`lotId`), enfermedad o condición (`diseaseName`), porcentaje de confianza (`confidencePct`), nivel de riesgo (`riskLevel`), dictamen (`verdict`) y fecha/hora de evaluación (`evaluatedAt`), EL SISTEMA DEBE validar y persistir el registro vinculado exclusivamente al agricultor.
- **RF-02:** SI la solicitud de evaluación contiene un `clientId` que ya fue almacenado previamente para ese agricultor, ENTONCES EL SISTEMA DEBE responder de forma idempotente retornando la evaluación existente sin crear registros duplicados.
- **RF-03:** SI el cuartel o el lote indicados en la evaluación no existen o pertenecen a otro agricultor, ENTONCES EL SISTEMA DEBE rechazar el registro respondiendo que el cuartel o lote no fue encontrado (`404`).
- **RF-04:** SI el porcentaje de confianza (`confidencePct`) se encuentra fuera del rango `[0, 100]`, ENTONCES EL SISTEMA DEBE rechazar la solicitud con un mensaje de validación en español.
- **RF-05:** SI el nivel de riesgo (`riskLevel`) no corresponde a uno de los niveles admitidos por el dominio (`Bajo`, `Medio`, `Alto`, `Crítico`), ENTONCES EL SISTEMA DEBE rechazar la solicitud indicando los valores permitidos en español.
- **RF-06:** CUANDO la evaluación proviene de una inspección realizada sin conexión, EL SISTEMA DEBE preservar como fecha oficial del evento la marca de tiempo de captura en campo (`evaluatedAt`) junto con su desfase de zona horaria, diferenciándola de la fecha de recepción en servidor (`createdAt`).

### Inmutabilidad y Consulta del Historial Fitosanitario (PB-28)
- **RF-07:** MIENTRAS una evaluación fitosanitaria se encuentre persistida en el sistema, EL SISTEMA DEBE tratarla como un registro histórico inmutable, impidiendo su sobrescritura o eliminación cuando se registren nuevas evaluaciones en el mismo lote.
- **RF-08:** CUANDO el agricultor consulta el historial fitosanitario (con filtros opcionales por `zoneId`, `lotId`, `riskLevel` o rango de fechas), EL SISTEMA DEBE retornar únicamente las evaluaciones pertenecientes a su cuenta, ordenadas desde la evaluación más reciente (`evaluatedAt`) hasta la más antigua.
- **RF-09:** CUANDO el agricultor consulta el detalle de una evaluación fitosanitaria por su identificador, EL SISTEMA DEBE retornar el dictamen completo, enfermedad, porcentaje de confianza, nivel de riesgo, fecha/hora y datos del cuartel y lote asociados.
- **RF-10:** SI un agricultor intenta consultar el detalle de una evaluación fitosanitaria perteneciente a otro agricultor, ENTONCES EL SISTEMA DEBE responder `404 No encontrado`.

---

## 6. Requisitos No Funcionales
- **RNF-01 (Desacoplamiento estricto del motor de IA):** El backend no ejecutará inferencia de imágenes ni cargará modelos de Machine Learning; operará exclusivamente sobre los metadatos y resultados del diagnóstico mediante payloads JSON ligeros.
- **RNF-02 (Inmutabilidad de Histórico):** No existirán operaciones de borrado ni alteración de dictámenes fitosanitarios históricos.
- **RNF-03 (Trazabilidad Temporal):** `evaluatedAt` se almacenará en UTC (`ISO 8601`) conservando el `timezoneOffset` de captura en campo.

---

## 7. Casos Límite
- **Porcentajes de confianza con decimales:** El motor de IA puede reportar `94.75` o `0.9475`. El contrato exigirá porcentaje en escala `0` a `100` (admitiendo hasta 2 decimales); si se recibe un valor negativo o mayor a `100`, se rechaza con `400 Bad Request`.
- **Evaluación de planta sana con riesgo "Bajo":** Cuando el módulo diagnosticador determine `"Hoja sana"`, el nivel de riesgo se registrará como `Bajo` y el dictamen reflejará ausencia de patología sin error de validación.
- **Múltiples evaluaciones seguidas en el mismo lote:** Si un agricultor escanea 10 plantas del mismo `"Cuartel Sur - Lote 2"` en 5 minutos (cada una con su propio `clientId`), las 10 evaluaciones se almacenan como entradas independientes en el historial sin pisarse entre sí.

---

## 8. Fuera de Alcance
- Procesamiento o inferencia de redes neuronales en el backend Node.js.
- Almacenamiento obligatorio de archivos binarios pesados de imagen en base de datos relacional (solo se admite un campo opcional de referencia/URL o identificador local de imagen `imageRef` si el cliente lo adjunta).
- Recomendación o dosificación automatizada de agroquímicos con validez legal.

---

## 9. Criterios de Finalización
- Todos los atributos requeridos por la Épica 4 (zona/cuartel, lote, enfermedad, % confianza, nivel de riesgo, fecha/hora y dictamen) están especificados bajo reglas EARS verificables.
- El límite de responsabilidad entre el módulo IA y el backend está explícitamente trazado.

---

## 10. Dudas Abiertas
- `[NECESITA ACLARACIÓN]` **Referencia a la fotografía capturada (`imageRef` / `imageUrl`):** Para las pantallas de historial del MVP, ¿basta con almacenar un string opcional `imageUrl` / `imageRef` (ruta local o URL si existe) junto con los datos del diagnóstico, sin que el backend tenga que subir binarios a un bucket S3/Cloud Storage? (En el plan técnico se incluye `imageRef` opcional como string para cubrir ambos casos sin bloquear el MVP).
