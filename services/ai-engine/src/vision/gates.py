"""Compuertas de control matemático previas a la IA (Óptica y Botánica) — Spec 001."""

from __future__ import annotations

from typing import Any

try:
    import cv2
except ImportError:  # pragma: no cover
    cv2 = None  # type: ignore[assignment]

try:
    import numpy as np
except ImportError:  # pragma: no cover
    np = None  # type: ignore[assignment]

from src.schemas.preprocessing import (
    ControlGateMetrics,
    GateRejectionResponse,
    SingleGateCheck,
)

DEFAULT_MIN_LAPLACIAN_VARIANCE = 100.0
DEFAULT_MIN_EXG_MEAN = 12.0


def compute_laplacian_variance(rgb_array: Any) -> float:
    """Calcula la varianza del operador Laplaciano sobre la imagen en escala de grises (RF-104).

    Si `cv2` está disponible utiliza `cv2.Laplacian(gray, cv2.CV_64F).var()`.
    En caso contrario aplica el kernel Laplaciano discreto 2D equivalente en NumPy:
        [[0,  1, 0],
         [1, -4, 1],
         [0,  1, 0]]
    """
    if np is not None and isinstance(rgb_array, np.ndarray):
        if cv2 is not None:
            gray = cv2.cvtColor(rgb_array, cv2.COLOR_RGB2GRAY)
            lap = cv2.Laplacian(gray, cv2.CV_64F)
            return float(lap.var())

        # Conversión estándar ITU-R BT.601 a escala de grises en float64
        r = rgb_array[:, :, 0].astype(np.float64)
        g = rgb_array[:, :, 1].astype(np.float64)
        b = rgb_array[:, :, 2].astype(np.float64)
        gray = 0.299 * r + 0.587 * g + 0.114 * b

        padded = np.pad(gray, pad_width=1, mode="reflect")
        lap = (
            padded[:-2, 1:-1]
            + padded[2:, 1:-1]
            + padded[1:-1, :-2]
            + padded[1:-1, 2:]
            - 4.0 * gray
        )
        return float(np.var(lap))

    raise TypeError("Se esperaba un array NumPy tridimensional RGB (H, W, 3).")


def compute_excess_green_mean(rgb_array: Any) -> float:
    """Calcula el índice botánico Excess Green promedio píxel a píxel: ExG = 2G - R - B (RF-105)."""
    if np is not None and isinstance(rgb_array, np.ndarray):
        r = rgb_array[:, :, 0].astype(np.float32)
        g = rgb_array[:, :, 1].astype(np.float32)
        b = rgb_array[:, :, 2].astype(np.float32)
        exg = (2.0 * g) - r - b
        return float(np.mean(exg))

    raise TypeError("Se esperaba un array NumPy tridimensional RGB (H, W, 3).")


def evaluate_control_gates(
    rgb_array: Any,
    min_laplacian: float = DEFAULT_MIN_LAPLACIAN_VARIANCE,
    min_exg: float = DEFAULT_MIN_EXG_MEAN,
) -> tuple[bool, ControlGateMetrics, GateRejectionResponse | None]:
    """Evalúa secuencialmente la Compuerta Óptica y la Compuerta Botánica (RF-104, RF-105).

    Si la Compuerta Óptica falla (< 100.0), rechaza de inmediato con HTTP 400.
    Si la Compuerta Botánica falla (< 12.0), rechaza de inmediato con HTTP 400 antes de llamar a Vertex AI.
    """
    lap_var = compute_laplacian_variance(rgb_array)
    optical_passed = lap_var >= min_laplacian

    if not optical_passed:
        exg_val = compute_excess_green_mean(rgb_array)
        metrics = ControlGateMetrics(
            optical_gate=SingleGateCheck(
                passed=False, value=lap_var, threshold=min_laplacian
            ),
            botanical_gate=SingleGateCheck(
                passed=exg_val >= min_exg, value=exg_val, threshold=min_exg
            ),
        )
        rejection = GateRejectionResponse(
            gate_failed="optical_gate",
            reason=(
                "La imagen está borrosa o fuera de foco. "
                "Por favor tome una foto más nítida de la hoja de vid."
            ),
            metrics={
                "laplacian_variance": lap_var,
                "threshold_required": min_laplacian,
            },
        )
        return False, metrics, rejection

    exg_mean = compute_excess_green_mean(rgb_array)
    botanical_passed = exg_mean >= min_exg
    metrics = ControlGateMetrics(
        optical_gate=SingleGateCheck(
            passed=True, value=lap_var, threshold=min_laplacian
        ),
        botanical_gate=SingleGateCheck(
            passed=botanical_passed, value=exg_mean, threshold=min_exg
        ),
    )

    if not botanical_passed:
        rejection = GateRejectionResponse(
            gate_failed="botanical_gate",
            reason="No se detectó suficiente tejido vegetal (hoja de vid) en la imagen.",
            metrics={
                "laplacian_variance": lap_var,
                "exg_mean": exg_mean,
                "threshold_required": min_exg,
            },
        )
        return False, metrics, rejection

    return True, metrics, None
