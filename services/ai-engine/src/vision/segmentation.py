"""Segmentación foliar y cálculo matemático de daño clorótico/necrótico — Spec 002."""

from __future__ import annotations

import numpy as np

from src.schemas.foliar import FoliarAnalysisResult


def _compute_hsv_channels(rgb_array: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Calcula saturación (S en 0..255) y valor/brillo (V en 0..255) vectorizados en NumPy."""
    rgb_f = rgb_array.astype(np.float32)
    max_c = np.max(rgb_f, axis=2)
    min_c = np.min(rgb_f, axis=2)
    delta = max_c - min_c

    v = max_c
    s = np.where(max_c > 0.0, (delta / np.maximum(max_c, 1.0)) * 255.0, 0.0)
    return s, v


def _healthy_green_mask(rgb_array: np.ndarray) -> np.ndarray:
    """Identifica píxeles de tejido foliar verde sano (clorofila activa: G domina sobre R y B)."""
    r = rgb_array[:, :, 0].astype(np.float32)
    g = rgb_array[:, :, 1].astype(np.float32)
    b = rgb_array[:, :, 2].astype(np.float32)
    exg = (2.0 * g) - r - b
    return (exg >= 10.0) & (g > r)


def segment_leaf_mask(rgb_array: np.ndarray) -> np.ndarray:
    """Separa la hoja del fondo mediante umbralización de color (RF-201).

    Captura tanto el tejido foliar verde sano como las zonas lesionadas (cloróticas/necróticas)
    dentro de la lámina foliar, excluyendo fondos acromáticos oscuros, grises o blancos.
    """
    if rgb_array.ndim != 3 or rgb_array.shape[2] != 3:
        raise ValueError("Se esperaba una matriz RGB tridimensional (H, W, 3).")

    r = rgb_array[:, :, 0].astype(np.float32)
    g = rgb_array[:, :, 1].astype(np.float32)
    b = rgb_array[:, :, 2].astype(np.float32)
    s, v = _compute_hsv_channels(rgb_array)

    healthy_green = _healthy_green_mask(rgb_array)
    # Tejido foliar con pérdida de clorofila (amarillo clorótico o marrón necrótico)
    lesion_tissue = (s >= 35.0) & (v >= 25.0) & (v <= 245.0) & (r >= g * 0.85) & (r > b)

    mask_leaf: np.ndarray = healthy_green | lesion_tissue
    return mask_leaf


def detect_chlorotic_and_necrotic_masks(
    rgb_array: np.ndarray,
    mask_leaf: np.ndarray,
) -> tuple[np.ndarray, np.ndarray]:
    """Detecta zonas cloróticas y necróticas donde el canal Rojo sube y el Verde cae (RF-202).

    Retorna:
        (mask_chlorotic, mask_necrotic)
    """
    healthy_green = _healthy_green_mask(rgb_array)
    _, v = _compute_hsv_channels(rgb_array)

    damaged_in_leaf = mask_leaf & (~healthy_green)
    # Clorosis: amarillamiento/mancha de aceite de brillo medio-alto (V >= 105)
    mask_chlorotic = damaged_in_leaf & (v >= 105.0)
    # Necrosis: tejido marrón/oscuro muerto (V < 105)
    mask_necrotic = damaged_in_leaf & (v < 105.0)

    return mask_chlorotic, mask_necrotic


def calculate_foliar_damage(rgb_array: np.ndarray) -> FoliarAnalysisResult:
    """Calcula con precisión matemática el % de superficie foliar afectada (RF-201, RF-202, RF-203)."""
    height, width, _ = rgb_array.shape
    total_image_pixels = int(height * width)

    mask_leaf = segment_leaf_mask(rgb_array)
    mask_chlorotic, mask_necrotic = detect_chlorotic_and_necrotic_masks(rgb_array, mask_leaf)
    mask_damaged = mask_chlorotic | mask_necrotic

    leaf_area_pixels = int(np.count_nonzero(mask_leaf))
    damaged_area_pixels = int(np.count_nonzero(mask_damaged))
    healthy_green_pixels = max(0, leaf_area_pixels - damaged_area_pixels)

    chlorotic_pixels = int(np.count_nonzero(mask_chlorotic))
    necrotic_pixels = int(np.count_nonzero(mask_necrotic))

    if leaf_area_pixels > 0:
        denom = float(leaf_area_pixels)
        damage_pct = round((damaged_area_pixels / denom) * 100.0, 2)
        chlorotic_pct = round((chlorotic_pixels / denom) * 100.0, 2)
        necrotic_pct = round((necrotic_pixels / denom) * 100.0, 2)
    else:
        damage_pct = 0.0
        chlorotic_pct = 0.0
        necrotic_pct = 0.0

    return FoliarAnalysisResult(
        total_image_pixels=total_image_pixels,
        leaf_area_pixels=leaf_area_pixels,
        healthy_green_pixels=healthy_green_pixels,
        damaged_area_pixels=damaged_area_pixels,
        foliar_damage_percentage=damage_pct,
        chlorotic_ratio=chlorotic_pct,
        necrotic_ratio=necrotic_pct,
    )
