"""Suite de tests unitarios deterministas para Spec 001 (Preprocesamiento y Compuertas)."""

from __future__ import annotations

import base64
import io

import numpy as np
import pytest
from PIL import Image

from src.vision.gates import (
    compute_excess_green_mean,
    compute_laplacian_variance,
    evaluate_control_gates,
)
from src.vision.preprocessing import (
    InvalidImagePayloadError,
    decode_image_to_rgb_bytesio,
    extract_image_bytes,
    preprocess_and_validate,
    resize_lanczos_max_dimension,
)


def _array_to_png_bytes(rgb_array: np.ndarray) -> bytes:
    """Codifica un array RGB en bytes PNG en memoria RAM."""
    buf = io.BytesIO()
    Image.fromarray(rgb_array, mode="RGB").save(buf, format="PNG")
    return buf.getvalue()


def _build_sharp_green_leaf_array(height: int = 400, width: int = 600) -> np.ndarray:
    """Construye una matriz sintética de hoja verde con nervaduras de alto contraste (nítida)."""
    arr = np.zeros((height, width, 3), dtype=np.uint8)
    arr[:, :, 0] = 35   # R bajo
    arr[:, :, 1] = 175  # G alto (ExG = 2*175 - 35 - 30 = 285 >> 12)
    arr[:, :, 2] = 30   # B bajo
    # Agregar nervaduras de alta frecuencia para superar varianza Laplaciana >= 100
    arr[::4, :, 1] = 245
    arr[1::4, :, 1] = 70
    arr[:, ::4, 0] = 90
    return arr


def _build_blurry_green_array(height: int = 300, width: int = 300) -> np.ndarray:
    """Construye una matriz verde completamente uniforme/desenfocada (Laplaciano = 0)."""
    arr = np.zeros((height, width, 3), dtype=np.uint8)
    arr[:, :, 0] = 40
    arr[:, :, 1] = 160
    arr[:, :, 2] = 40
    return arr


def _build_sharp_gray_wall_array(height: int = 300, width: int = 300) -> np.ndarray:
    """Construye una matriz gris nítida (Laplaciano >= 100, pero ExG = 0 < 12.0)."""
    arr = np.full((height, width, 3), 120, dtype=np.uint8)
    arr[::2, ::2, :] = 220
    arr[1::2, 1::2, :] = 30
    return arr


def test_rf101_rf102_decode_multipart_and_base64_in_ram() -> None:
    """Verifica que bytes crudos y Base64 produzcan la misma matriz RGB en RAM (RF-101, RF-102)."""
    leaf_arr = _build_sharp_green_leaf_array(120, 160)
    raw_png = _array_to_png_bytes(leaf_arr)
    b64_str = "data:image/png;base64," + base64.b64encode(raw_png).decode("ascii")

    bytes_from_raw = extract_image_bytes(raw_png)
    bytes_from_b64 = extract_image_bytes(b64_str)
    assert bytes_from_raw == bytes_from_b64

    _, arr_raw, dims_raw = decode_image_to_rgb_bytesio(bytes_from_raw)
    _, arr_b64, dims_b64 = decode_image_to_rgb_bytesio(bytes_from_b64)

    assert dims_raw == (160, 120)
    assert dims_b64 == (160, 120)
    assert arr_raw.shape == (120, 160, 3)
    assert np.array_equal(arr_raw, arr_b64)


def test_rf103_smart_resize_lanczos_max_800px() -> None:
    """Verifica que una foto 4K (4000x3000) se reduzca a 800x600 con Lanczos (RF-103)."""
    large_img = Image.new("RGB", (4000, 3000), color=(40, 180, 40))
    resized_pil, rgb_arr, jpeg_bytes, processed_dims = resize_lanczos_max_dimension(
        large_img, max_dim=800
    )

    assert processed_dims == (800, 600)
    assert resized_pil.size == (800, 600)
    assert rgb_arr.shape == (600, 800, 3)
    assert len(jpeg_bytes) > 100

    # Una imagen menor a 800px no debe agrandarse
    small_img = Image.new("RGB", (640, 480), color=(40, 180, 40))
    _, _, _, small_dims = resize_lanczos_max_dimension(small_img, max_dim=800)
    assert small_dims == (640, 480)


def test_rf104_optical_gate_rejects_blurry_image() -> None:
    """Verifica que una imagen con varianza Laplaciana < 100 sea rechazada por optical_gate (RF-104)."""
    blurry = _build_blurry_green_array()
    lap_var = compute_laplacian_variance(blurry)
    assert lap_var < 100.0

    raw_bytes = _array_to_png_bytes(blurry)
    result = preprocess_and_validate(raw_bytes)

    assert result.passed_gates is False
    assert result.rejection is not None
    assert result.rejection.gate_failed == "optical_gate"
    rejection_dict = result.rejection.to_dict()
    assert rejection_dict["status"] == "rejected"
    assert rejection_dict["metrics"]["laplacian_variance"] < 100.0


def test_rf105_botanical_gate_rejects_non_vegetal_image() -> None:
    """Verifica que una imagen nítida sin verdor (ExG < 12.0) sea rechazada por botanical_gate (RF-105)."""
    wall = _build_sharp_gray_wall_array()
    lap_var = compute_laplacian_variance(wall)
    exg_mean = compute_excess_green_mean(wall)

    assert lap_var >= 100.0
    assert exg_mean < 12.0

    raw_bytes = _array_to_png_bytes(wall)
    result = preprocess_and_validate(raw_bytes)

    assert result.passed_gates is False
    assert result.rejection is not None
    assert result.rejection.gate_failed == "botanical_gate"
    rejection_dict = result.rejection.to_dict()
    assert rejection_dict["metrics"]["exg_mean"] < 12.0


def test_valid_sharp_green_leaf_passes_all_gates() -> None:
    """Verifica que una hoja verde nítida supere ambas compuertas."""
    leaf = _build_sharp_green_leaf_array()
    raw_bytes = _array_to_png_bytes(leaf)
    result = preprocess_and_validate(raw_bytes)

    assert result.passed_gates is True
    assert result.rejection is None
    assert result.gate_metrics.optical_gate.passed is True
    assert result.gate_metrics.optical_gate.value >= 100.0
    assert result.gate_metrics.botanical_gate.passed is True
    assert result.gate_metrics.botanical_gate.value >= 12.0


def test_invalid_payload_raises_error() -> None:
    """Verifica que payloads corruptos o vacíos lancen InvalidImagePayloadError."""
    with pytest.raises(InvalidImagePayloadError):
        extract_image_bytes(b"")
    with pytest.raises(InvalidImagePayloadError):
        extract_image_bytes("%%%no-es-base64%%%")
    with pytest.raises(InvalidImagePayloadError):
        decode_image_to_rgb_bytesio(b"not-an-image")
