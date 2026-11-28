"""Preprocesamiento en RAM (BytesIO + Pillow Lanczos <= 800px + NumPy) — Spec 001."""

from __future__ import annotations

import base64
import binascii
import io
from typing import Any

from PIL import Image, UnidentifiedImageError

try:
    import numpy as np
except ImportError:  # pragma: no cover
    np = None  # type: ignore[assignment]

from src.schemas.preprocessing import PreprocessedImageResult
from src.vision.gates import evaluate_control_gates

MAX_IMAGE_DIMENSION_PX = 800
DEFAULT_JPEG_QUALITY = 85


class InvalidImagePayloadError(ValueError):
    """Error lanzado cuando los bytes o el string Base64 no representan una imagen válida."""


def extract_image_bytes(payload: bytes | str) -> bytes:
    """Extrae los bytes binarios desde un buffer multipart o un string Base64 (RF-101).

    Soporta strings Base64 puros o con prefijo Data URI (`data:image/jpeg;base64,...`).
    """
    if isinstance(payload, (bytes, bytearray)):
        raw = bytes(payload)
        if not raw:
            raise InvalidImagePayloadError("El archivo de imagen enviado está vacío.")
        return raw

    if isinstance(payload, str):
        cleaned = payload.strip()
        if not cleaned:
            raise InvalidImagePayloadError("La cadena Base64 enviada está vacía.")
        if "," in cleaned and cleaned.lower().startswith("data:"):
            cleaned = cleaned.split(",", 1)[1].strip()
        try:
            raw = base64.b64decode(cleaned, validate=True)
        except (binascii.Error, ValueError) as exc:
            raise InvalidImagePayloadError("El contenido Base64 de la imagen es inválido.") from exc
        if not raw:
            raise InvalidImagePayloadError("La decodificación Base64 produjo 0 bytes.")
        return raw

    raise InvalidImagePayloadError("Formato de carga no soportado; use bytes binarios o Base64.")


def _pil_to_rgb_array(pil_img: Image.Image) -> Any:
    """Convierte una imagen PIL RGB en una matriz NumPy 3D (H, W, 3) uint8 en memoria RAM."""
    if np is not None:
        return np.asarray(pil_img, dtype=np.uint8)
    # Fallback en memoria si numpy no está cargado aún
    width, height = pil_img.size
    raw = pil_img.tobytes()
    return {"width": width, "height": height, "raw_rgb": raw}


def decode_image_to_rgb_bytesio(raw_bytes: bytes) -> tuple[Image.Image, Any, tuple[int, int]]:
    """Decodifica los bytes directamente en memoria RAM usando BytesIO (RF-102).

    Retorna:
        (pil_image_rgb, rgb_array, (original_width, original_height))
    """
    if not raw_bytes:
        raise InvalidImagePayloadError("No se recibieron bytes de imagen.")

    buffer = io.BytesIO(raw_bytes)
    try:
        with Image.open(buffer) as img:
            rgb_img = img.convert("RGB")
            original_dims = (rgb_img.width, rgb_img.height)
            rgb_array = _pil_to_rgb_array(rgb_img)
            return rgb_img, rgb_array, original_dims
    except (UnidentifiedImageError, OSError, ValueError) as exc:
        raise InvalidImagePayloadError(
            "No fue posible decodificar la imagen en memoria RAM."
        ) from exc


def resize_lanczos_max_dimension(
    pil_img: Image.Image,
    max_dim: int = MAX_IMAGE_DIMENSION_PX,
    jpeg_quality: int = DEFAULT_JPEG_QUALITY,
) -> tuple[Image.Image, Any, bytes, tuple[int, int]]:
    """Redimensiona la imagen en RAM con interpolación Lanczos a un máximo de 800px (RF-103).

    Si el lado mayor supera `max_dim`, reduce proporcionalmente usando `Image.Resampling.LANCZOS`.
    Exporta el resultado a `image/jpeg` en un buffer `io.BytesIO` sin tocar el disco.
    """
    width, height = pil_img.size
    longest_side = max(width, height)

    if longest_side > max_dim:
        scale = max_dim / float(longest_side)
        new_width = max(1, int(round(width * scale)))
        new_height = max(1, int(round(height * scale)))
        resized_img = pil_img.resize((new_width, new_height), resample=Image.Resampling.LANCZOS)
    else:
        resized_img = pil_img.copy()

    processed_dims = (resized_img.width, resized_img.height)
    rgb_array = _pil_to_rgb_array(resized_img)

    out_buffer = io.BytesIO()
    resized_img.save(out_buffer, format="JPEG", quality=jpeg_quality, optimize=True)
    jpeg_bytes = out_buffer.getvalue()

    return resized_img, rgb_array, jpeg_bytes, processed_dims


def preprocess_and_validate(
    payload: bytes | str,
    max_dim: int = MAX_IMAGE_DIMENSION_PX,
    min_laplacian: float = 100.0,
    min_exg: float = 12.0,
) -> PreprocessedImageResult:
    """Pipeline completo de Spec 001: Decodificación en RAM -> Lanczos <= 800px -> Compuertas."""
    raw_bytes = extract_image_bytes(payload)
    pil_img, _, original_dims = decode_image_to_rgb_bytesio(raw_bytes)
    _, resized_rgb_array, jpeg_bytes, processed_dims = resize_lanczos_max_dimension(
        pil_img, max_dim=max_dim
    )

    passed, gate_metrics, rejection = evaluate_control_gates(
        resized_rgb_array,
        min_laplacian=min_laplacian,
        min_exg=min_exg,
    )

    return PreprocessedImageResult(
        rgb_array=resized_rgb_array,
        jpeg_bytes=jpeg_bytes,
        original_dimensions=original_dims,
        processed_dimensions=processed_dims,
        passed_gates=passed,
        gate_metrics=gate_metrics,
        rejection=rejection,
    )
