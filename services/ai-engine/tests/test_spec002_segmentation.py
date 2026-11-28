"""Suite de tests unitarios deterministas para Spec 002 (Segmentación Foliar y Daño)."""

from __future__ import annotations

import numpy as np
import pytest

from src.schemas.foliar import FoliarAnalysisResult
from src.vision.segmentation import (
    calculate_foliar_damage,
    detect_chlorotic_and_necrotic_masks,
    segment_leaf_mask,
)


def test_rf201_rf203_healthy_green_leaf_zero_damage() -> None:
    """Hoja 100% verde sana sobre fondo gris acromático debe reportar 0.0% de daño (RF-201, RF-203)."""
    # Fondo gris acromático (S=0, ExG=0) de 200x200
    img = np.full((200, 200, 3), 120, dtype=np.uint8)
    # Hoja central de 100x100 (10,000 píxeles) verde sana: RGB = (40, 180, 40)
    img[50:150, 50:150] = [40, 180, 40]

    result = calculate_foliar_damage(img)

    assert result.total_image_pixels == 40000
    assert result.leaf_area_pixels == 10000
    assert result.healthy_green_pixels == 10000
    assert result.damaged_area_pixels == 0
    assert result.foliar_damage_percentage == 0.0
    assert result.chlorotic_ratio == 0.0
    assert result.necrotic_ratio == 0.0


def test_rf202_rf203_exact_25_percent_foliar_damage() -> None:
    """Hoja con un cuadrante (25%) dañado por clorosis y necrosis devuelve exactamente 25.0% (RF-202, RF-203)."""
    # Fondo negro acromático de 400x400
    img = np.zeros((400, 400, 3), dtype=np.uint8)
    # Lámina foliar de 200x200 = 40,000 píxeles inicialmente verde sana
    img[100:300, 100:300] = [35, 175, 35]

    # Cuadrante superior izquierdo de la hoja (100x100 = 10,000 píxeles = 25% de la hoja):
    # Mitad clorótica amarilla (50x100 = 5,000 px = 12.5%): R sube (210), G cae (185), B bajo (40)
    img[100:150, 100:200] = [210, 185, 40]
    # Mitad necrótica marrón oscura (50x100 = 5,000 px = 12.5%): R=90, G=50, B=25 (V=90 < 105)
    img[150:200, 100:200] = [90, 50, 25]

    result = calculate_foliar_damage(img)

    assert result.leaf_area_pixels == 40000
    assert result.damaged_area_pixels == 10000
    assert result.healthy_green_pixels == 30000
    assert result.foliar_damage_percentage == 25.0
    assert result.chlorotic_ratio == 12.5
    assert result.necrotic_ratio == 12.5


def test_rf201_background_does_not_skew_leaf_damage() -> None:
    """Verifica que cambiar el tamaño del fondo no altere el porcentaje de daño de la hoja."""
    small_bg = np.full((200, 200, 3), 240, dtype=np.uint8)
    small_bg[50:150, 50:150] = [40, 180, 40]
    small_bg[50:100, 50:150] = [200, 170, 35]  # 50% clorótico

    large_bg = np.full((600, 600, 3), 15, dtype=np.uint8)
    large_bg[250:350, 250:350] = [40, 180, 40]
    large_bg[250:300, 250:350] = [200, 170, 35]  # 50% clorótico

    res_small = calculate_foliar_damage(small_bg)
    res_large = calculate_foliar_damage(large_bg)

    assert res_small.foliar_damage_percentage == 50.0
    assert res_large.foliar_damage_percentage == 50.0


def test_foliar_schema_validation() -> None:
    """Verifica que FoliarAnalysisResult rechace porcentajes fuera de [0, 100]."""
    with pytest.raises(ValueError):
        FoliarAnalysisResult(
            total_image_pixels=100,
            leaf_area_pixels=50,
            healthy_green_pixels=0,
            damaged_area_pixels=60,
            foliar_damage_percentage=120.0,
            chlorotic_ratio=0.0,
            necrotic_ratio=0.0,
        )
