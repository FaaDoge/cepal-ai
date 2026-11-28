# Spec 004 — Retorno, Serialización JSON, Reintentos y Despliegue en Cloud Run + Docker

## 1. Objetivo
Garantizar la resiliencia ante límites de cuota o saturación de Vertex AI mediante reintentos automáticos, consolidar las métricas matemáticas de Python junto con el dictamen clínico de Gemini 2.5 Flash en una respuesta JSON limpia (`HTTP 200`), y empaquetar el servicio en un contenedor Docker ligero (`python:3.12-slim`) optimizado para **Google Cloud Run**.

## 2. Manejo de Errores y Reintentos Automáticos (Resiliencia)
- **Errores Transitorios y de Cuota**:
  - Si Vertex AI devuelve error de límite de cuota (`HTTP 429 Resource Exhausted`) o saturación temporal (`HTTP 503 Service Unavailable` / `500`), Python aplica un algoritmo de **reintento automático con Exponential Backoff + Jitter** (ej. hasta 3 intentos con esperas base de `1s`, `2s`, `4s`).
- **Timeouts y Errores Controlados**:
  - Si tras los reintentos la nube sigue saturada, el servidor devuelve un JSON estructurado (`HTTP 503`) indicando temporalidad sin exponer trazas internas ni credenciales.

## 3. Contrato de Serialización JSON Final (`HTTP 200 OK`)
Cuando la imagen supera las compuertas y Vertex AI emite el dictamen, Python une sus métricas matemáticas con la respuesta de Gemini en un único JSON limpio:

```json
{
  "status": "success",
  "context": {
    "region": "Tarija, Bolivia",
    "model": "gemini-2.5-flash"
  },
  "telemetry": {
    "total_response_time_ms": 1420.5,
    "cv_processing_time_ms": 38.2,
    "vertex_inference_time_ms": 1382.3,
    "original_dimensions": [4000, 3000],
    "processed_dimensions": [800, 600],
    "analyzed_pixels": 480000
  },
  "control_gates": {
    "optical_gate": {
      "passed": true,
      "laplacian_variance": 284.6,
      "threshold": 100.0
    },
    "botanical_gate": {
      "passed": true,
      "exg_mean": 29.4,
      "threshold": 12.0
    }
  },
  "foliar_analysis": {
    "leaf_area_pixels": 312400,
    "damaged_area_pixels": 57794,
    "foliar_damage_percentage": 18.5
  },
  "clinical_dictamen": {
    "pathogen_scientific_name": "Plasmopara viticola",
    "pathogen_common_name": "Mildiú de la vid",
    "severity_level": "Moderado",
    "morphological_observations": "Manchas de aceite con halo clorótico en el haz y esporulación blanquecina en el envés en estado de brotación/floración.",
    "treatment_recipe_20l": {
      "commercial_product": "Oxicloruro de Cobre 85% PM / Metalaxil + Mancozeb",
      "dose_per_20l_backpack": "50 g por mochila fumigadora de 20 litros de agua",
      "application_notes": "Aplicar cubriendo uniformemente el envés de las hojas en horas de baja radiación solar."
    },
    "carencia_and_lmr": {
      "pre_harvest_interval_days": 21,
      "lmr_warning": "Respetar estrictamente los 21 días antes de la vendimia para no exceder el LMR ni afectar la fermentación en vinificación o inocuidad en uva de mesa."
    }
  }
}
```

## 4. Contenedor Docker y Ejecución en Google Cloud Run
- **Imagen Base**: `python:3.12-slim` (Debian slim ligero).
- **Características Operativas en Cloud Run**:
  - Ejecución **serverless sobre CPU estándar** (sin GPUs costosas).
  - Escalado automático a cero instancias (`min-instances = 0`) cuando no se reciben fotos para costo cero en reposo.
  - Arranque rápido en segundos al recibir una petición HTTP en el puerto `$PORT` (por defecto `8080`).

## 5. Criterios de Aceptación y Tests
- [ ] Ante un fallo simulado `429` en el primer intento a Vertex AI, el cliente reintenta automáticamente y completa la petición con `HTTP 200`.
- [ ] La respuesta `HTTP 200` contiene simultáneamente `telemetry`, `control_gates`, `foliar_analysis` y `clinical_dictamen` con la receta para mochila de 20L y plazos de carencia/LMR.
- [ ] El `Dockerfile` construye sobre `python:3.12-slim` y expone el servidor HTTP en `$PORT`.
