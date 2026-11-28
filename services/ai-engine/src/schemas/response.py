"""Esquema del JSON final consolidado (Métricas Python + Dictamen Gemini) — Spec 004."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any

from src.schemas.clinical import ClinicalDictamen
from src.schemas.foliar import FoliarAnalysisResult
from src.schemas.preprocessing import ControlGateMetrics


@dataclass(frozen=True)
class TelemetryMetrics:
    """Telemetría de tiempos de respuesta y píxeles procesados en memoria RAM (RF-402)."""

    total_response_time_ms: float
    cv_processing_time_ms: float
    vertex_inference_time_ms: float
    original_dimensions: tuple[int, int]
    processed_dimensions: tuple[int, int]
    analyzed_pixels: int

    def to_dict(self) -> dict[str, Any]:
        return {
            "total_response_time_ms": round(self.total_response_time_ms, 2),
            "cv_processing_time_ms": round(self.cv_processing_time_ms, 2),
            "vertex_inference_time_ms": round(self.vertex_inference_time_ms, 2),
            "original_dimensions": list(self.original_dimensions),
            "processed_dimensions": list(self.processed_dimensions),
            "analyzed_pixels": self.analyzed_pixels,
        }


@dataclass(frozen=True)
class FullDiagnosisResponse:
    """Respuesta JSON final consolidada devuelta con HTTP 200 OK (RF-402, RF-403)."""

    telemetry: TelemetryMetrics
    control_gates: ControlGateMetrics
    foliar_analysis: FoliarAnalysisResult
    clinical_dictamen: ClinicalDictamen
    region: str = "Tarija, Bolivia"
    model: str = "gemini-2.5-flash"

    def to_dict(self) -> dict[str, Any]:
        return {
            "status": "success",
            "context": {
                "region": self.region,
                "model": self.model,
            },
            "telemetry": self.telemetry.to_dict(),
            "control_gates": self.control_gates.to_dict(),
            "foliar_analysis": self.foliar_analysis.to_dict(),
            "clinical_dictamen": self.clinical_dictamen.to_dict(),
        }
