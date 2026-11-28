"""Suite de tests unitarios deterministas para Spec 003 (Integración con Vertex AI Gemini 2.5 Flash)."""

from __future__ import annotations

import json
from dataclasses import dataclass
from typing import Any

import pytest

from src.ai.prompts import build_diagnostic_user_prompt, build_tarija_system_prompt
from src.ai.vertex_client import (
    ask_agronomist_conversation,
    configure_gcp_credentials,
    diagnose_leaf_with_vertex,
    pack_image_part,
)
from src.schemas.clinical import TreatmentRecipe20L
from src.schemas.foliar import FoliarAnalysisResult
from src.schemas.preprocessing import ControlGateMetrics, SingleGateCheck


@dataclass
class _FakeVertexResponse:
    text: str


class _FakeVertexModels:
    def __init__(self, response_text: str) -> None:
        self.response_text = response_text
        self.last_call: dict[str, Any] = {}

    def generate_content(self, *, model: str, contents: list[Any], config: Any) -> _FakeVertexResponse:
        self.last_call = {"model": model, "contents": contents, "config": config}
        return _FakeVertexResponse(text=self.response_text)


class _FakeVertexClient:
    def __init__(self, response_text: str) -> None:
        self.models = _FakeVertexModels(response_text=response_text)


def _sample_foliar_metrics() -> FoliarAnalysisResult:
    return FoliarAnalysisResult(
        total_image_pixels=480000,
        leaf_area_pixels=300000,
        healthy_green_pixels=240000,
        damaged_area_pixels=60000,
        foliar_damage_percentage=20.0,
        chlorotic_ratio=14.0,
        necrotic_ratio=6.0,
    )


def _sample_gate_metrics() -> ControlGateMetrics:
    return ControlGateMetrics(
        optical_gate=SingleGateCheck(passed=True, value=260.4, threshold=100.0),
        botanical_gate=SingleGateCheck(passed=True, value=31.2, threshold=12.0),
    )


def _sample_gemini_json_response() -> str:
    return json.dumps(
        {
            "pathogen_scientific_name": "Plasmopara viticola",
            "pathogen_common_name": "Mildiú de la vid",
            "severity_level": "Moderado",
            "morphological_observations": (
                "Manchas de aceite con halo amarillo en el haz y esporulación algodonosa "
                "blanquecina en el envés de la hoja."
            ),
            "treatment_recipe_20l": {
                "commercial_product": "Ridomil Gold MZ 68 WG / Acrobat MZ / Cupravit",
                "dose_per_20l_backpack": "50 g por mochila fumigadora de 20 litros de agua",
                "application_notes": "Mojar bien el envés foliar temprano por la mañana.",
            },
            "tarija_market_info": {
                "local_disease_info": (
                    "El Mildiú es la enfermedad más frecuente en el Valle de Tarija tras lluvias "
                    "y mañanas con rocío en Uriondo y Calamuchita."
                ),
                "where_to_buy_in_tarija": (
                    "Preguntar en casas agropecuarias del Mercado Campesino de Tarija (Av. Panamericana), "
                    "Agripac Boliviana, Mainter, Ciagro, Semexa o agroquímicas en Uriondo."
                ),
            },
        },
        ensure_ascii=False,
    )


def test_rf301_configure_gcp_credentials_reads_project_id() -> None:
    """Verifica que se detecte el project_id desde gcp-credentials.json (RF-301)."""
    project_id, location = configure_gcp_credentials()
    assert project_id == "minecraft-hardcore-508002"
    assert location == "us-central1"


def test_rf302_pack_image_part_creates_jpeg_part() -> None:
    """Verifica el empaquetado binario types.Part.from_bytes con MIME image/jpeg (RF-302)."""
    part = pack_image_part(b"\xff\xd8\xff\xe0fake-jpeg-bytes", mime_type="image/jpeg")
    if hasattr(part, "inline_data") and part.inline_data is not None:
        assert part.inline_data.mime_type == "image/jpeg"
        assert part.inline_data.data == b"\xff\xd8\xff\xe0fake-jpeg-bytes"
    else:
        assert part["mime_type"] == "image/jpeg"


def test_rf303_prompts_inject_tarija_products_stores_and_python_metrics() -> None:
    """Verifica que el System Prompt y User Prompt inyecten productos y tiendas de Tarija y % de daño (RF-303)."""
    sys_prompt = build_tarija_system_prompt(hoy="2026-02-20")
    user_prompt = build_diagnostic_user_prompt(
        foliar_metrics=_sample_foliar_metrics(),
        gate_metrics=_sample_gate_metrics(),
        hoy="2026-02-20",
    )

    assert "Tarija" in sys_prompt
    assert "Ridomil Gold MZ" in sys_prompt
    assert "Mercado Campesino" in sys_prompt
    assert "20 litros" in sys_prompt

    assert "20.00%" in user_prompt
    assert "260.40" in user_prompt
    assert "31.20" in user_prompt


def test_rf304_rf305_diagnose_leaf_with_vertex_mock() -> None:
    """Verifica la inferencia multimodal con Gemini 2.5 Flash y validación del dictamen (RF-304, RF-305)."""
    fake_client = _FakeVertexClient(response_text=_sample_gemini_json_response())
    dictamen = diagnose_leaf_with_vertex(
        jpeg_bytes=b"\xff\xd8\xff\xe0optimized-leaf",
        foliar_metrics=_sample_foliar_metrics(),
        gate_metrics=_sample_gate_metrics(),
        hoy="2026-03-01",
        vertex_client=fake_client,
    )

    assert fake_client.models.last_call["model"] == "gemini-2.5-flash"
    assert dictamen.pathogen_scientific_name == "Plasmopara viticola"
    assert dictamen.severity_level == "Moderado"
    assert "Ridomil Gold MZ" in dictamen.treatment_recipe_20l.commercial_product
    assert "20 litros" in dictamen.treatment_recipe_20l.dose_per_20l_backpack
    assert "Mercado Campesino" in dictamen.tarija_market_info.where_to_buy_in_tarija


def test_rf305_rejects_recipe_not_calibrated_to_20l() -> None:
    """Verifica que TreatmentRecipe20L exija dosis calibrada para mochila de 20L (RF-305)."""
    with pytest.raises(ValueError, match="20"):
        TreatmentRecipe20L(
            commercial_product="Azufre Mojable",
            dose_per_20l_backpack="3 kg por hectárea",
            application_notes="Espolvorear",
        )


def test_rf306_conversational_agronomist_follow_up() -> None:
    """Verifica el modo conversacional agronómico contextualizado para Tarija (RF-306)."""
    fake_client = _FakeVertexClient(
        response_text="En el Valle de Tarija puedes conseguir Ridomil Gold MZ o Cupravit en la zona del Mercado Campesino."
    )
    resp = ask_agronomist_conversation(
        question="¿Dónde consigo productos para el Mildiú en Tarija?",
        hoy="2026-11-28",
        history=[{"role": "assistant", "content": "Diagnóstico previo: Mildiú moderado (18.5%)."}],
        vertex_client=fake_client,
    )

    assert fake_client.models.last_call["model"] == "gemini-2.5-flash"
    assert "Tarija" in resp.answer
    assert resp.region == "Tarija, Bolivia"
