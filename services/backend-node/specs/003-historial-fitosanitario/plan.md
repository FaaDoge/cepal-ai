# Plan Técnico 003-historial-fitosanitario — Almacenamiento y Consulta de Evaluaciones Fitosanitarias

- **Especificación asociada:** `specs/003-historial-fitosanitario/spec.md`
- **Cobertura:** Épica 4 (PB-20, PB-21, PB-22, PB-23, PB-24, PB-25, PB-28 / HU-15 a HU-21)
- **Rama Git sugerida:** `feat/backend-ep04-historial-fitosanitario` (creada desde `backend`)

---

## 1. Arquitectura, Archivos y Responsabilidades

| Archivo / Ruta | Responsabilidad |
|---|---|
| `prisma/schema.prisma` | Modelo `PhytosanitaryEvaluation` y enum `RiskLevel` (`LOW`, `MEDIUM`, `HIGH`, `CRITICAL`), relaciones con `User`, `Zone`, `Lot`, e índice único `@@unique([userId, clientId])`. |
| `src/domain/phytosanitary.rules.ts` | **Funciones puras**: normalización y validación de `confidencePct` (`0..100`), mapeo bidireccional de niveles de riesgo (`LOW` <-> `"Bajo"`, `MEDIUM` <-> `"Medio"`, `HIGH` <-> `"Alto"`, `CRITICAL` <-> `"Crítico"`), y construcción de resumen de dictamen por defecto si el cliente envía solo la enfermedad. |
| `src/schemas/phytosanitary.schema.ts` | Esquemas Zod (`createEvaluationSchema`, `queryEvaluationsSchema`, `evaluationIdParamSchema`) con mensajes de validación en español. |
| `src/services/phytosanitary.service.ts` | Creación idempotente por `(userId, clientId)`, verificación de propiedad de `zoneId` y `lotId`, listado filtrado por cuartel/lote/riesgo/fechas y consulta de detalle aislado por agricultor. |
| `src/controllers/phytosanitary.controller.ts` | Adaptador HTTP para `POST /api/v1/phytosanitary`, `GET /api/v1/phytosanitary` y `GET /api/v1/phytosanitary/:id`. |
| `src/routes/phytosanitary.routes.ts` | Definición de rutas protegidas por `authMiddleware` y documentación OpenAPI. |
| `tests/unit/phytosanitary.rules.test.ts` | Pruebas unitarias de funciones puras de validación de confianza, niveles de riesgo y formateo de dictamen. |
| `tests/integration/phytosanitary.test.ts` | Pruebas Supertest de ingesta idempotente, rechazo de confianza fuera de rango, filtros de historial por cuartel/lote y aislamiento `404` entre agricultores. |

---

## 2. Modelo de Datos (Prisma) y Contratos HTTP

### Entidad `PhytosanitaryEvaluation` en `schema.prisma`
- **`RiskLevel` (Enum interno en inglés, expuesto con etiqueta en español):**
  - `LOW` ("Bajo")
  - `MEDIUM` ("Medio")
  - `HIGH` ("Alto")
  - `CRITICAL` ("Crítico")
- **Campos de `PhytosanitaryEvaluation`:**
  - `id` (UUID PK)
  - `clientId` (UUID — clave de idempotencia offline por agricultor)
  - `userId` (UUID FK -> `User`)
  - `zoneId` (UUID FK -> `Zone`)
  - `lotId` (UUID FK -> `Lot`)
  - `diseaseName` (String — ej. `"Oídio"`, `"Mildiu"`, `"Hoja sana"`)
  - `confidencePct` (Float — rango `0.0` a `100.0`)
  - `riskLevel` (`RiskLevel`)
  - `verdict` (String — dictamen o recomendación emitida por el diagnosticador)
  - `imageRef` (String? — referencia o URI opcional de la muestra)
  - `evaluatedAt` (DateTime — fecha/hora UTC exacta de la evaluación en campo)
  - `timezoneOffset` (String, default `"-04:00"`)
  - `createdAt` (DateTime — fecha/hora de persistencia en servidor)
  - Restricción única: `@@unique([userId, clientId])`
  - Índices de consulta: `@@index([userId, zoneId, lotId, evaluatedAt])`, `@@index([userId, riskLevel])`

### Endpoints REST (`/api/v1/phytosanitary`)
1. `POST /api/v1/phytosanitary` (Auth) -> `201 Created` / `200 OK` (si `clientId` ya existía). Registra una evaluación fitosanitaria generada por el módulo diagnosticador.
2. `GET /api/v1/phytosanitary` (Auth) -> `200 OK`. Lista el historial fitosanitario del agricultor autenticado (filtros opcionales: `zoneId`, `lotId`, `riskLevel`, `from`, `to`), ordenado por `evaluatedAt DESC`.
3. `GET /api/v1/phytosanitary/:id` (Auth) -> `200 OK` con el detalle completo y dictamen | `404` si no existe o pertenece a otro agricultor.

---

## 3. Funciones Puras y Lógica de Dominio (`src/domain/phytosanitary.rules.ts`)

1. `parseRiskLevelInput(input: string): RiskLevel`
   - Acepta tanto los códigos técnicos (`LOW`, `MEDIUM`, `HIGH`, `CRITICAL`) como las etiquetas en español (`Bajo`, `Medio`, `Alto`, `Crítico`, con o sin tilde, insensible a mayúsculas) para facilitar la integración con el frontend y el módulo IA sin fricción.
2. `mapRiskLevelToSpanish(level: RiskLevel): 'Bajo' | 'Medio' | 'Alto' | 'Crítico'`
   - Devuelve la etiqueta exacta en español para las vistas de Historial.
3. `normalizeConfidencePct(value: number): number`
   - Valida que `0 <= value <= 100` y redondea a 2 decimales (`Math.round(value * 100) / 100`).
4. `buildDefaultVerdict(diseaseName: string, riskLevel: RiskLevel, confidencePct: number): string`
   - Si el payload no incluye texto en `verdict`, genera un dictamen estructurado determinístico en español: `"Detección de ${diseaseName} con ${confidencePct}% de confianza. Nivel de riesgo ${mapRiskLevelToSpanish(riskLevel)}."`.

---

## 4. Algoritmos en Pseudocódigo

### Algoritmo 1: Ingesta Idempotente de Evaluación Fitosanitaria (`RF-01` a `RF-07`)
```text
FUNCIÓN recordPhytosanitaryEvaluation(userId, payload):
  // 1. Verificar idempotencia por clientId dentro del agricultor
  existing = PhytoRepository.findByUserAndClientId(userId, payload.clientId)
  SI existing != NULO ENTONCES
    RETORNAR { evaluation: formatEvaluation(existing), isIdempotentHit: VERDADERO }
  FIN SI

  // 2. Verificar pertenencia de la zona/cuartel y lote al agricultor autenticado
  lot = LotRepository.findFirst({ where: { id: payload.lotId, zoneId: payload.zoneId, userId: userId } })
  SI lot == NULO ENTONCES
    LANZAR NotFoundError("La zona o lote indicado no fue encontrado")
  FIN SI

  // 3. Normalizar campos de dominio mediante funciones puras
  riskEnum = parseRiskLevelInput(payload.riskLevel)
  confidence = normalizeConfidencePct(payload.confidencePct)
  verdictText = payload.verdict?.trim() || buildDefaultVerdict(payload.diseaseName, riskEnum, confidence)

  // 4. Insertar registro histórico inmutable (apéndice puro)
  created = PhytoRepository.create({
    userId,
    clientId: payload.clientId,
    zoneId: payload.zoneId,
    lotId: payload.lotId,
    diseaseName: payload.diseaseName.trim(),
    confidencePct: confidence,
    riskLevel: riskEnum,
    verdict: verdictText,
    imageRef: payload.imageRef,
    evaluatedAt: payload.evaluatedAt ?? AHORA_UTC(),
    timezoneOffset: payload.timezoneOffset ?? "-04:00"
  })

  RETORNAR { evaluation: formatEvaluation(created), isIdempotentHit: FALSO }
FIN FUNCIÓN
```

---

## 5. Decisiones Técnicas y Alternativas Descartadas

1. **Ingesta desacoplada por JSON desde el cliente/orquestador vs. Proxy sincrónico desde el backend hacia `services/ai-engine`:**
   - *Decisión:* El backend expone `POST /api/v1/phytosanitary` (y su equivalente por lotes en `/api/v1/sync`) recibiendo el resultado estructurado del diagnóstico junto con el `clientId`.
   - *Alternativa descartada:* Que el backend reciba la imagen cruda y llame sincrónicamente por HTTP al contenedor `ai-engine` antes de guardar.
   - *Justificación:* En modo offline o móvil, el diagnóstico puede ocurrir antes de tener conexión a internet con el backend central, o el frontend puede invocar al motor diagnosticador y luego persistir/sincronizar el resultado. Además, mantiene el backend 100% libre de dependencias del servicio de IA y permite testear la Épica 4 de forma autónoma.
2. **Aceptación flexible de `riskLevel` en español e inglés en la entrada (`Bajo`/`LOW`, `Crítico`/`CRITICAL`) vs. Enum rígido solo en inglés:**
   - *Decisión:* Normalizar en `parseRiskLevelInput` tanto etiquetas en español como códigos en inglés, almacenando el enum tipado en BD y respondiendo con ambos (`riskLevel` y `riskLevelLabel`).
   - *Alternativa descartada:* Rechazar peticiones si el frontend o el módulo de IA envían `"Alto"` en lugar de `"HIGH"`.
   - *Justificación:* Evita errores de integración entre los 3 integrantes del equipo durante la competencia.

---

## 6. Estrategia de Tests (Vitest + Supertest)

- **Tests Unitarios (`tests/unit/phytosanitary.rules.test.ts`):**
  - `parseRiskLevelInput`: convierte `"Bajo"`, `"bajo"`, `"LOW"`, `"Crítico"`, `"critico"`, `"CRITICAL"` correctamente y lanza error ante valores desconocidos.
  - `normalizeConfidencePct`: acepta `0`, `100`, `87.456` (-> `87.46`) y rechaza `-1` o `100.1`.
  - `buildDefaultVerdict`: genera dictamen legible en español cuando no se provee uno explícito.
- **Tests de Integración (`tests/integration/phytosanitary.test.ts`):**
  - Registrar evaluación fitosanitaria asociada a `"Cuartel Sur - Lote 2"` (`201`) con enfermedad `"Oídio"`, confianza `92.5%`, riesgo `"Alto"` y fecha de captura.
  - Reenviar la misma evaluación con idéntico `clientId` retorna `200 OK` sin duplicar filas en PostgreSQL.
  - Registrar segunda evaluación en el mismo lote verifica que ambas coexisten en `GET /api/v1/phytosanitary` ordenadas por `evaluatedAt DESC`.
  - Rechazar con `400` porcentaje de confianza `120` o `-5` y nivel de riesgo inválido.
  - Rechazar con `404` cuando se intenta asociar una evaluación a un cuartel/lote de otro agricultor o consultar un diagnóstico ajeno.
