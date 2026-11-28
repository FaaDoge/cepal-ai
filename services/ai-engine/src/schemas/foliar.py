"""Esquemas tipados para segmentación foliar y cálculo de daño (Spec 002)."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any


@dataclass(frozen=True)
class FoliarAnalysisResult:
    """Resultado matemático del análisis de superficie foliar y daño (RF-203)."""

    total_image_pixels: int
    leaf_area_pixels: int
    healthy_green_pixels: int
    damaged_area_pixels: int
    foliar_damage_percentage: float
    chlorotic_ratio: float
    necrotic_ratio: float

    def __post_init__(self) -> None:
        if not (0.0 <= self.foliar_damage_percentage <= 100.0):
            raise ValueError("El porcentaje de daño foliar debe estar entre 0.0 y 100.0.")
        if not (0.0 <= self.chlorotic_ratio <= 100.0):
            raise ValueError("El porcentaje clorótico debe estar entre 0.0 y 100.0.")
        if not (0.0 <= self.necrotic_ratio <= 100.0):
            raise ValueError("El porcentaje necrótico debe estar entre 0.0 y 100.0.")

    def to_dict(self) -> dict[str, Any]:
        return {
            "total_image_pixels": self.total_image_pixels,
            "leaf_area_pixels": self.leaf_area_pixels,
            "healthy_green_pixels": self.healthy_green_pixels,
            "damaged_area_pixels": self.damaged_area_pixels,
            "foliar_damage_percentage": round(self.foliar_damage_percentage, 2),
            "chlorotic_ratio": round(self.chlorotic_ratio, 2),
            "necrotic_ratio": round(self.necrotic_ratio, 2),
        }
