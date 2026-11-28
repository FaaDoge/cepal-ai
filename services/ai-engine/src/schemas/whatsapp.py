"""Esquemas de eventos entrantes y mensajes salientes de WhatsApp — Spec 005."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any, Literal


@dataclass(frozen=True)
class WhatsAppIncomingMessage:
    """Mensaje normalizado recibido en el webhook de WhatsApp (RF-501, RF-505)."""

    sender_phone: str
    message_type: Literal["image", "text"]
    media_id_or_url: str | None = None
    text_body: str | None = None
    message_id: str | None = None
    phone_number_id: str | None = None


@dataclass(frozen=True)
class WhatsAppOutgoingMessage:
    """Mensaje de respuesta enviado por WhatsApp al viticultor (RF-503, RF-504, RF-505)."""

    recipient_phone: str
    text: str
    phone_number_id: str | None = None

    def to_meta_cloud_payload(self) -> dict[str, Any]:
        """Serializa al formato oficial de WhatsApp Cloud API (Meta Graph API)."""
        return {
            "messaging_product": "whatsapp",
            "recipient_type": "individual",
            "to": self.recipient_phone,
            "type": "text",
            "text": {"preview_url": False, "body": self.text},
        }
