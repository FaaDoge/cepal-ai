"""Algoritmo de reintento automático con Exponential Backoff para Vertex AI — Spec 004."""

from __future__ import annotations

import time
from typing import Callable, TypeVar

T = TypeVar("T")


class VertexTransientQuotaError(RuntimeError):
    """Error transitorio o límite de cuota (HTTP 429 / 503) en Vertex AI."""

    def __init__(self, message: str, status_code: int = 429) -> None:
        super().__init__(message)
        self.status_code = status_code


class VertexQuotaExhaustedError(RuntimeError):
    """Error lanzado cuando Vertex AI sigue saturado tras agotar todos los reintentos automáticos."""


def _is_retryable_vertex_exception(exc: Exception) -> bool:
    """Determina si una excepción de Vertex AI es reintentable (cuota 429 o saturación 503/500)."""
    if isinstance(exc, VertexTransientQuotaError):
        return True

    status_code = getattr(exc, "code", None) or getattr(exc, "status_code", None)
    if status_code in (429, 500, 502, 503, 504):
        return True

    msg = str(exc).lower()
    retry_tokens = (
        "429",
        "503",
        "resource_exhausted",
        "resource exhausted",
        "quota",
        "rate limit",
        "unavailable",
        "overloaded",
    )
    return any(token in msg for token in retry_tokens)


def execute_with_retry(
    fn: Callable[[], T],
    max_attempts: int = 3,
    base_delay_s: float = 1.0,
    sleep_fn: Callable[[float], None] = time.sleep,
) -> T:
    """Ejecuta `fn` con reintento automático Exponential Backoff ante saturación o límite de cuota (RF-401)."""
    if max_attempts < 1:
        raise ValueError("max_attempts debe ser al menos 1.")

    last_exc: Exception | None = None
    for attempt in range(1, max_attempts + 1):
        try:
            return fn()
        except Exception as exc:
            if not _is_retryable_vertex_exception(exc):
                raise
            last_exc = exc
            if attempt >= max_attempts:
                break
            delay = base_delay_s * (2 ** (attempt - 1))
            sleep_fn(delay)

    raise VertexQuotaExhaustedError(
        f"El servicio de Vertex AI continúa saturado tras {max_attempts} intentos: {last_exc}"
    ) from last_exc
