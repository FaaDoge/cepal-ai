"""Esquemas para el preprocesamiento en memoria RAM y compuertas de control (Spec 001)."""

from __future__ import annotations

from dataclasses import asdict, dataclass, field
from typing import Any, Literal


@dataclass(frozen=True)
class Base64ImageRequest:
    """Solicitud HTTP POST con imagen codificada en Base64 (RF-101)."""

    image_base64: str


@dataclass(frozen=True)
class SingleGateCheck:
    """Resultado individual de una compuerta matemática."""

    passed: bool
    value: float
    threshold: float


@dataclass(frozen=True)
class ControlGateMetrics:
    """Métricas consolidadas de las compuertas óptica y botánica (RF-104, RF-105)."""

    optical_gate: SingleGateCheck
    botanical_gate: SingleGateCheck

    def to_dict(self) -> dict[str, Any]:
        return {
            "optical_gate": {
                "passed": self.optical_gate.passed,
                "laplacian_variance": round(self.optical_gate.value, 2),
                "threshold": self.optical_gate.threshold,
            },
            "botanical_gate": {
                "passed": self.botanical_gate.passed,
                "exg_mean": round(self.botanical_gate.value, 2),
                "threshold": self.botanical_gate.threshold,
            },
        }


@dataclass(frozen=True)
class GateRejectionResponse:
    """Respuesta HTTP 400 cuando una imagen es rechazada por una compuerta previa a la IA."""

    gate_failed: Literal["optical_gate", "botanical_gate"]
    reason: str
    metrics: dict[str, float]
    status: str = field(default="rejected", init=False)

    def to_dict(self) -> dict[str, Any]:
        return {
            "status": self.status,
            "gate_failed": self.gate_failed,
            "reason": self.reason,
            "metrics": {k: round(float(v), 2) for k, v in self.metrics.items()},
        }


@dataclass(frozen=True)
class PreprocessedImageResult:
    """Resultado de preprocesamiento en RAM y evaluación de compuertas (Spec 001)."""

    rgb_array: Any  # np.ndarray (H, W, 3) uint8
    jpeg_bytes: bytes
    original_dimensions: tuple[int, int]  # (width, height)
    processed_dimensions: tuple[int, int]  # (width, height)
    passed_gates: bool
    gate_metrics: ControlGateMetrics
    rejection: GateRejectionResponse | None = None
