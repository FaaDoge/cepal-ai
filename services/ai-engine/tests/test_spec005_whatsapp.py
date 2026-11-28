"""Suite de tests unitarios y de integración para Spec 005 (Canal WhatsApp Offline en Campo)."""

from __future__ import annotations

import io
import json
from dataclasses import dataclass
from typing import Any

import numpy as np
from fastapi.testclient import TestClient
from PIL import Image

from src.main import app
from src.schemas.whatsapp import WhatsAppOutgoingMessage
from src.whatsapp.handler import handle_whatsapp_webhook


@dataclass
class _FakeVertexMsg:
    text: str


class _FakeVertexModels:
    def __init__(self, text: str) -> None:
        self.text = text
        self.calls = 0

    def generate_content(self, **kwargs: Any) -> _FakeVertexMsg:
        self.calls += 1
        return _FakeVertexMsg(text=self.text)


class _FakeVertexClient:
    def __init__(self, text: str) -> None:
        self.models = _FakeVertexModels(text=text)


def _sample_mildiu_dictamen_json() -> str:
    return json.dumps(
        {
            "pathogen_scientific_name": "Plasmopara viticola",
            "pathogen_common_name": "Mildiú de la vid",
            "severity_level": "Severo",
            "morphological_observations": "Manchas de aceite extensas y esporulación blanca en el envés.",
            "treatment_recipe_20l": {
                "commercial_product": "Ridomil Gold MZ 68 WG / Acrobat MZ / Curzate M8",
                "dose_per_20l_backpack": "50 g por mochila fumigadora de 20 litros de agua",
                "application_notes": "Fumigar cubriendo envés y racimos.",
            },
            "tarija_market_info": {
                "local_disease_info": "El Mildiú es la enfermedad más común en Tarija después de lluvias en el valle.",
                "where_to_buy_in_tarija": (
                    "Casas agropecuarias del Mercado Campesino de Tarija (Av. Panamericana), "
                    "Agripac Boliviana, Mainter, Ciagro o agroquímicas en Uriondo."
                ),
            },
        },
        ensure_ascii=False,
    )


def _sharp_green_leaf_bytes() -> bytes:
    arr = np.zeros((300, 300, 3), dtype=np.uint8)
    arr[:, :, 0] = 35
    arr[:, :, 1] = 180
    arr[:, :, 2] = 30
    arr[::3, :, 1] = 240
    arr[1::3, :, 1] = 80
    arr[0:150, 0:150] = [210, 175, 35]
    buf = io.BytesIO()
    Image.fromarray(arr, mode="RGB").save(buf, format="PNG")
    return buf.getvalue()


def _blurry_image_bytes() -> bytes:
    arr = np.full((200, 200, 3), 90, dtype=np.uint8)
    buf = io.BytesIO()
    Image.fromarray(arr, mode="RGB").save(buf, format="PNG")
    return buf.getvalue()


def test_rf501_verify_whatsapp_webhook_get_challenge() -> None:
    """Verifica el handshake GET /webhook/whatsapp con hub.challenge (RF-501)."""
    client = TestClient(app)
    res = client.get(
        "/webhook/whatsapp",
        params={
            "hub.mode": "subscribe",
            "hub.verify_token": "cepal-tarija-verify-token",
            "hub.challenge": "987654321",
        },
    )
    assert res.status_code == 200
    assert res.text == "987654321"


def test_rf502_rf504_whatsapp_valid_photo_sends_each_section_in_separate_message() -> None:
    """Verifica que una foto válida en WhatsApp envíe cada sección en un mensaje separado (3 mensajes)."""
    sent_messages: list[WhatsAppOutgoingMessage] = []
    vertex_mock = _FakeVertexClient(text=_sample_mildiu_dictamen_json())

    meta_webhook_payload = {
        "object": "whatsapp_business_account",
        "entry": [
            {
                "id": "1001",
                "changes": [
                    {
                        "field": "messages",
                        "value": {
                            "messages": [
                                {
                                    "from": "59171234567",
                                    "id": "wamid.tarija.sections.001",
                                    "type": "image",
                                    "image": {"id": "media_hoja_vid_01"},
                                }
                            ]
                        },
                    }
                ],
            }
        ],
    }

    result = handle_whatsapp_webhook(
        payload=meta_webhook_payload,
        hoy="2026-02-10",
        media_downloader_fn=lambda _: _sharp_green_leaf_bytes(),
        whatsapp_sender_fn=lambda msg: sent_messages.append(msg),
        vertex_client=vertex_mock,
    )

    assert result["status"] == "processed_image"
    assert result["pipeline_status_code"] == 200
    assert result["messages_sent_count"] == 3
    assert len(sent_messages) == 3

    # Mensaje 1: Dictamen y enfermedad en Tarija
    assert "Plasmopara viticola" in sent_messages[0].text
    assert "Mildiú de la vid" in sent_messages[0].text

    # Mensaje 2: Productos comerciales en Tarija y dosis para mochila de 20 litros
    assert "Ridomil Gold MZ" in sent_messages[1].text
    assert "20 litros" in sent_messages[1].text

    # Mensaje 3: Tiendas en Tarija donde preguntar (sin plazo de carencia ni LMR)
    assert "Mercado Campesino" in sent_messages[2].text
    assert "LMR" not in sent_messages[2].text


def test_rf503_whatsapp_blurry_photo_rejected_by_gate_without_calling_vertex() -> None:
    """Verifica que una foto borrosa enviada por WhatsApp sea rechazada sin llamar a Vertex AI (RF-503)."""
    sent_messages: list[WhatsAppOutgoingMessage] = []
    vertex_mock = _FakeVertexClient(text=_sample_mildiu_dictamen_json())

    payload = {
        "sender_phone": "59171234567",
        "message_type": "image",
        "media_id_or_url": "media_borrosa_01",
    }

    result = handle_whatsapp_webhook(
        payload=payload,
        hoy="2026-02-10",
        media_downloader_fn=lambda _: _blurry_image_bytes(),
        whatsapp_sender_fn=lambda msg: sent_messages.append(msg),
        vertex_client=vertex_mock,
    )

    assert result["status"] == "processed_image"
    assert result["pipeline_status_code"] == 400
    assert vertex_mock.models.calls == 0
    assert len(sent_messages) == 1
    assert "foto borrosa o fuera de foco" in sent_messages[0].text.lower()


def test_rf505_whatsapp_conversational_text_splits_sections_into_separate_messages() -> None:
    """Verifica que una respuesta conversacional con secciones envíe cada sección en un mensaje separado (RF-505)."""
    sent_messages: list[WhatsAppOutgoingMessage] = []
    vertex_mock = _FakeVertexClient(
        text=(
            "🍇 ENFERMEDADES COMUNES EN TARIJA\n"
            "• Mildiú y Oídio (Ceniza).\n"
            "---SECCION---\n"
            "🏪 TIENDAS EN TARIJA\n"
            "• Casas agropecuarias del Mercado Campesino y Uriondo (mochila de 20 litros)."
        )
    )

    payload = {
        "sender_phone": "59171234567",
        "message_type": "text",
        "text_body": "¿Qué enfermedades son comunes en Tarija y dónde compro los productos?",
    }

    result = handle_whatsapp_webhook(
        payload=payload,
        hoy="2026-02-10",
        whatsapp_sender_fn=lambda msg: sent_messages.append(msg),
        vertex_client=vertex_mock,
    )

    assert result["status"] == "processed_text"
    assert result["messages_sent_count"] == 2
    assert len(sent_messages) == 2
    assert "Mildiú" in sent_messages[0].text
    assert "Mercado Campesino" in sent_messages[1].text
