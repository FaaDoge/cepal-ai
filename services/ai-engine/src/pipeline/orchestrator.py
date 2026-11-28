"""Orquestador del pipeline completo (Preprocesamiento -> Compuertas -> Segmentación -> Vertex AI) — Spec 004."""

from __future__ import annotations

import time
from dataclasses import dataclass
from datetime import date
from typing import Any, Callable

from src.ai.retry import VertexQuotaExhaustedError, execute_with_retry
from src.ai.vertex_client import DEFAULT_GEMINI_MODEL, diagnose_leaf_with_vertex
from src.schemas.clinical import ClinicalDictamen
from src.schemas.foliar import FoliarAnalysisResult
from src.schemas.preprocessing import PreprocessedImageResult
from src.schemas.response import FullDiagnosisResponse, TelemetryMetrics
from src.vision.preprocessing import InvalidImagePayloadError, preprocess_and_validate
from src.vision.segmentation import calculate_foliar_damage


@dataclass(frozen=True)
class PipelineExecutionOutput:
    """Salida tipada del orquestador con código de estado HTTP y cuerpo serializable."""

    status_code: int
    body: dict[str, Any]
    diagnosis: FullDiagnosisResponse | None = None


def assemble_final_diagnosis_json(
    preprocessed: PreprocessedImageResult,
    foliar: FoliarAnalysisResult,
    dictamen: ClinicalDictamen,
    cv_time_ms: float,
    vertex_time_ms: float,
    model_id: str = DEFAULT_GEMINI_MODEL,
) -> FullDiagnosisResponse:
    """Une las métricas calculadas por Python con el dictamen que devolvió Gemini (RF-402, RF-403)."""
    total_ms = cv_time_ms + vertex_time_ms
    telemetry = TelemetryMetrics(
        total_response_time_ms=total_ms,
        cv_processing_time_ms=cv_time_ms,
        vertex_inference_time_ms=vertex_time_ms,
        original_dimensions=preprocessed.original_dimensions,
        processed_dimensions=preprocessed.processed_dimensions,
        analyzed_pixels=foliar.total_image_pixels,
    )
    return FullDiagnosisResponse(
        telemetry=telemetry,
        control_gates=preprocessed.gate_metrics,
        foliar_analysis=foliar,
        clinical_dictamen=dictamen,
        model=model_id,
    )


def run_full_analysis_pipeline(
    payload: bytes | str,
    hoy: str | None = None,
    vertex_client: Any | None = None,
    sleep_fn: Callable[[float], None] = time.sleep,
    max_attempts: int = 3,
    min_laplacian: float = 100.0,
    min_exg: float = 12.0,
) -> PipelineExecutionOutput:
    """Ejecuta el pipeline completo de diagnóstico fitosanitario en memoria RAM (RF-401 a RF-403)."""
    effective_hoy = hoy or date.today().isoformat()
    t0_cv = time.perf_counter()

    try:
        preprocessed = preprocess_and_validate(
            payload=payload,
            min_laplacian=min_laplacian,
            min_exg=min_exg,
        )
    except InvalidImagePayloadError as exc:
        return PipelineExecutionOutput(
            status_code=400,
            body={
                "status": "rejected",
                "gate_failed": "payload_validation",
                "reason": str(exc),
            },
        )

    if not preprocessed.passed_gates or preprocessed.rejection is not None:
        return PipelineExecutionOutput(
            status_code=400,
            body=preprocessed.rejection.to_dict(),  # type: ignore[union-attr]
        )

    foliar_metrics = calculate_foliar_damage(preprocessed.rgb_array)
    cv_time_ms = (time.perf_counter() - t0_cv) * 1000.0

    t0_vertex = time.perf_counter()
    try:
        dictamen = execute_with_retry(
            fn=lambda: diagnose_leaf_with_vertex(
                jpeg_bytes=preprocessed.jpeg_bytes,
                foliar_metrics=foliar_metrics,
                gate_metrics=preprocessed.gate_metrics,
                hoy=effective_hoy,
                vertex_client=vertex_client,
            ),
            max_attempts=max_attempts,
            sleep_fn=sleep_fn,
        )
    except VertexQuotaExhaustedError as exc:
        return PipelineExecutionOutput(
            status_code=503,
            body={
                "status": "error",
                "error_code": "VERTEX_AI_QUOTA_EXHAUSTED",
                "reason": (
                    "El servicio de inteligencia artificial en la nube está temporalmente saturado. "
                    "Por favor intente nuevamente en unos segundos."
                ),
                "detail": str(exc),
            },
        )

    vertex_time_ms = (time.perf_counter() - t0_vertex) * 1000.0

    full_response = assemble_final_diagnosis_json(
        preprocessed=preprocessed,
        foliar=foliar_metrics,
        dictamen=dictamen,
        cv_time_ms=cv_time_ms,
        vertex_time_ms=vertex_time_ms,
    )
    return PipelineExecutionOutput(
        status_code=200,
        body=full_response.to_dict(),
        diagnosis=full_response,
    )
