"""Suite de tests unitarios y de integración para Spec 004 (Reintentos, Orquestador y API HTTP)."""

from __future__ import annotations

import base64
import io
import json
from dataclasses import dataclass
from typing import Any

import numpy as np
import pytest
from fastapi.testclient import TestClient
from PIL import Image

from src.ai.retry import (
    VertexQuotaExhaustedError,
    VertexTransientQuotaError,
    execute_with_retry,
)
from src.main import app
from src.pipeline.orchestrator import run_full_analysis_pipeline


@dataclass
class _FakeResponse:
    text: str


class _FlakyVertexModels:
    """Simula errores de cuota 429 en los primeros N llamados y luego responde con éxito."""

    def __init__(self, fail_times: int, success_json: str) -> None:
        self.fail_times = fail_times
        self.success_json = success_json
        self.attempts = 0

    def generate_content(self, **kwargs: Any) -> _FakeResponse:
        self.attempts += 1
        if self.attempts <= self.fail_times:
            raise VertexTransientQuotaError("429 Resource Exhausted: Quota exceeded", status_code=429)
        return _FakeResponse(text=self.success_json)


class _FlakyVertexClient:
    def __init__(self, fail_times: int, success_json: str) -> None:
        self.models = _FlakyVertexModels(fail_times=fail_times, success_json=success_json)


def _valid_gemini_dictamen_json() -> str:
    return json.dumps(
        {
            "pathogen_scientific_name": "Uncinula necator",
            "pathogen_common_name": "Oídio de la vid (Ceniza)",
            "severity_level": "Moderado",
            "morphological_observations": (
                "Micelio pulverulento blanquecino-grisáceo en el haz y envés foliar "
                "durante estado fenológico de grano tamaño arveja."
            ),
            "treatment_recipe_20l": {
                "commercial_product": "Kumulus DF (Azufre Mojable 80% WG) / Folicur 250 EW (Tebuconazol)",
                "dose_per_20l_backpack": "60 g por mochila fumigadora de 20 litros de agua",
                "application_notes": "Aplicar con temperatura menor a 28°C para evitar fitotoxicidad.",
            },
            "tarija_market_info": {
                "local_disease_info": (
                    "El Oídio o Ceniza es muy común en el Valle de Tarija durante días secos y templados."
                ),
                "where_to_buy_in_tarija": (
                    "Casas agropecuarias del Mercado Campesino de Tarija (Av. Panamericana), "
                    "Agripac Boliviana, Mainter, Ciagro o tiendas agrícolas en Uriondo."
                ),
            },
        },
        ensure_ascii=False,
    )


def _create_sharp_damaged_leaf_png_bytes() -> bytes:
    """Crea una hoja verde nítida con 25% de área dañada en memoria RAM."""
    arr = np.zeros((400, 400, 3), dtype=np.uint8)
    arr[:, :, 0] = 35
    arr[:, :, 1] = 175
    arr[:, :, 2] = 30
    arr[::4, :, 1] = 230
    arr[1::4, :, 1] = 85
    arr[0:200, 0:200, 0] = 215
    arr[0:200, 0:200, 1] = 180
    arr[0:200, 0:200, 2] = 35
    buf = io.BytesIO()
    Image.fromarray(arr, mode="RGB").save(buf, format="PNG")
    return buf.getvalue()


def _create_blurry_png_bytes() -> bytes:
    arr = np.full((200, 200, 3), 100, dtype=np.uint8)
    buf = io.BytesIO()
    Image.fromarray(arr, mode="RGB").save(buf, format="PNG")
    return buf.getvalue()


def test_rf401_retry_recovers_from_transient_429() -> None:
    """Verifica que execute_with_retry se recupere de 2 fallos 429 usando exponential backoff (RF-401)."""
    delays: list[float] = []
    client = _FlakyVertexClient(fail_times=2, success_json=_valid_gemini_dictamen_json())

    result = execute_with_retry(
        fn=lambda: client.models.generate_content(model="gemini-2.5-flash", contents=[], config={}),
        max_attempts=3,
        base_delay_s=1.0,
        sleep_fn=lambda d: delays.append(d),
    )

    assert client.models.attempts == 3
    assert delays == [1.0, 2.0]
    assert "Uncinula necator" in result.text


def test_rf401_retry_raises_when_quota_exhausted() -> None:
    """Verifica que tras 3 fallos 429 consecutivos se lance VertexQuotaExhaustedError (RF-401)."""
    client = _FlakyVertexClient(fail_times=5, success_json=_valid_gemini_dictamen_json())

    with pytest.raises(VertexQuotaExhaustedError):
        execute_with_retry(
            fn=lambda: client.models.generate_content(model="gemini-2.5-flash", contents=[], config={}),
            max_attempts=3,
            sleep_fn=lambda _: None,
        )


def test_rf402_rf403_orchestrator_merges_python_metrics_and_gemini_dictamen() -> None:
    """Verifica que el orquestador fusione telemetría, compuertas, daño foliar y dictamen en JSON HTTP 200."""
    leaf_png = _create_sharp_damaged_leaf_png_bytes()
    client = _FlakyVertexClient(fail_times=1, success_json=_valid_gemini_dictamen_json())

    out = run_full_analysis_pipeline(
        payload=leaf_png,
        hoy="2026-02-15",
        vertex_client=client,
        sleep_fn=lambda _: None,
    )

    assert out.status_code == 200
    body = out.body
    assert body["status"] == "success"
    assert body["context"]["region"] == "Tarija, Bolivia"
    assert body["context"]["model"] == "gemini-2.5-flash"
    assert body["control_gates"]["optical_gate"]["passed"] is True
    assert body["control_gates"]["botanical_gate"]["passed"] is True
    assert body["foliar_analysis"]["foliar_damage_percentage"] > 0.0
    assert body["clinical_dictamen"]["pathogen_scientific_name"] == "Uncinula necator"
    assert "20 litros" in body["clinical_dictamen"]["treatment_recipe_20l"]["dose_per_20l_backpack"]
    assert "Mercado Campesino" in body["clinical_dictamen"]["tarija_market_info"]["where_to_buy_in_tarija"]


def test_rf403_fastapi_endpoints_multipart_base64_and_rejection() -> None:
    """Verifica los endpoints HTTP POST /api/v1/analyze (multipart, Base64 y rechazo 400) y GET /health."""
    app.state.vertex_client = _FlakyVertexClient(
        fail_times=0, success_json=_valid_gemini_dictamen_json()
    )
    http_client = TestClient(app)

    health_res = http_client.get("/health")
    assert health_res.status_code == 200
    assert health_res.json()["status"] == "ok"

    leaf_png = _create_sharp_damaged_leaf_png_bytes()
    res_multipart = http_client.post(
        "/api/v1/analyze",
        files={"file": ("hoja_tarija.png", leaf_png, "image/png")},
    )
    assert res_multipart.status_code == 200
    assert res_multipart.json()["clinical_dictamen"]["pathogen_scientific_name"] == "Uncinula necator"

    b64_leaf = base64.b64encode(leaf_png).decode("ascii")
    res_b64 = http_client.post(
        "/api/v1/analyze",
        json={"image_base64": b64_leaf, "hoy": "2026-03-10"},
    )
    assert res_b64.status_code == 200
    assert res_b64.json()["status"] == "success"

    blurry_png = _create_blurry_png_bytes()
    res_blurry = http_client.post(
        "/api/v1/analyze",
        files={"file": ("borrosa.png", blurry_png, "image/png")},
    )
    assert res_blurry.status_code == 400
    assert res_blurry.json()["gate_failed"] == "optical_gate"
