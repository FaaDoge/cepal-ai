"""Manejador del webhook de WhatsApp en memoria RAM (Offline-to-Online Pipeline) — Spec 005."""

from __future__ import annotations

import base64
import os
from datetime import date
from pathlib import Path
from typing import Any, Callable

import httpx

from src.ai.vertex_client import ask_agronomist_conversation
from src.pipeline.orchestrator import run_full_analysis_pipeline
from src.schemas.whatsapp import WhatsAppIncomingMessage, WhatsAppOutgoingMessage
from src.whatsapp.formatter import (
    clean_text_for_whatsapp,
    format_whatsapp_diagnosis_sections,
    format_whatsapp_gate_rejection,
    split_whatsapp_conversational_sections,
)

_ENV_FILE_PATH = Path(__file__).resolve().parents[2] / ".env"


def load_local_env_file(env_path: Path = _ENV_FILE_PATH, override: bool = True) -> None:
    """Carga automáticamente las variables de services/ai-engine/.env si existe."""
    if not env_path.is_file():
        return
    for raw_line in env_path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, val = line.split("=", 1)
        key = key.strip()
        val = val.strip().strip('"').strip("'")
        if key and val and not val.startswith("PEGA_AQUI_"):
            if override:
                os.environ[key] = val
            else:
                os.environ.setdefault(key, val)


load_local_env_file()

# Memoria ligera de contexto reciente en RAM por teléfono para seguimiento conversacional
_SESSION_HISTORY: dict[str, list[dict[str, str]]] = {}
_PROCESSED_MESSAGE_IDS: set[str] = set()


def parse_whatsapp_incoming_event(payload: dict[str, Any]) -> WhatsAppIncomingMessage | None:
    """Extrae de forma pura el mensaje entrante desde WhatsApp Cloud API (Meta) o formato simplificado/Twilio (RF-501)."""
    if "sender_phone" in payload and "message_type" in payload:
        return WhatsAppIncomingMessage(
            sender_phone=str(payload["sender_phone"]),
            message_type=payload["message_type"],
            media_id_or_url=payload.get("media_id_or_url") or payload.get("image_base64"),
            text_body=payload.get("text_body"),
            message_id=payload.get("message_id"),
            phone_number_id=payload.get("phone_number_id"),
        )

    entries = payload.get("entry") or []
    for entry in entries:
        for change in entry.get("changes") or []:
            value = change.get("value") or {}
            metadata = value.get("metadata") or {}
            incoming_phone_id = metadata.get("phone_number_id")
            if str(incoming_phone_id) == "123456123":
                continue
            messages = value.get("messages") or []
            if not messages:
                continue
            msg = messages[0]
            sender = str(msg.get("from", ""))
            msg_type = msg.get("type", "")
            msg_id = msg.get("id")

            if msg_type == "image":
                img_obj = msg.get("image") or {}
                media_ref = img_obj.get("url") or img_obj.get("id") or img_obj.get("base64")
                if sender and media_ref:
                    return WhatsAppIncomingMessage(
                        sender_phone=sender,
                        message_type="image",
                        media_id_or_url=str(media_ref),
                        message_id=msg_id,
                        phone_number_id=str(incoming_phone_id) if incoming_phone_id else None,
                    )

            if msg_type == "text":
                text_obj = msg.get("text") or {}
                body = text_obj.get("body", "")
                if sender and body:
                    return WhatsAppIncomingMessage(
                        sender_phone=sender,
                        message_type="text",
                        text_body=str(body),
                        message_id=msg_id,
                        phone_number_id=str(incoming_phone_id) if incoming_phone_id else None,
                    )

    return None


def default_whatsapp_media_downloader(media_id_or_url: str) -> bytes:
    """Descarga los bytes de la imagen de WhatsApp directamente en memoria RAM (RF-502)."""
    if media_id_or_url.startswith("data:image/"):
        b64_part = media_id_or_url.split(",", 1)[1]
        return base64.b64decode(b64_part)

    load_local_env_file(override=True)
    token = os.environ.get("WHATSAPP_ACCESS_TOKEN", "")
    headers = {"Authorization": f"Bearer {token}"} if token else {}

    with httpx.Client(timeout=20.0, follow_redirects=True) as client:
        if media_id_or_url.startswith(("http://", "https://")):
            resp = client.get(media_id_or_url, headers=headers)
            resp.raise_for_status()
            return resp.content

        meta_url = f"https://graph.facebook.com/v21.0/{media_id_or_url}"
        meta_resp = client.get(meta_url, headers=headers)
        meta_resp.raise_for_status()
        signed_url = meta_resp.json()["url"]
        media_resp = client.get(signed_url, headers=headers)
        media_resp.raise_for_status()
        return media_resp.content


def default_whatsapp_message_sender(outgoing: WhatsAppOutgoingMessage) -> dict[str, Any]:
    """Envía un mensaje de respuesta a WhatsApp Cloud API."""
    load_local_env_file(override=True)
    token = os.environ.get("WHATSAPP_ACCESS_TOKEN", "")
    phone_number_id = outgoing.phone_number_id or os.environ.get("WHATSAPP_PHONE_NUMBER_ID", "")
    payload = outgoing.to_meta_cloud_payload()

    if not token or not phone_number_id:
        return {"dispatched": False, "payload": payload}

    url = f"https://graph.facebook.com/v21.0/{phone_number_id}/messages"
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
    }
    with httpx.Client(timeout=15.0) as client:
        resp = client.post(url, headers=headers, json=payload)
        if resp.status_code >= 400:
            print(
                f"[WHATSAPP SEND ERROR] status={resp.status_code} "
                f"phone_number_id={phone_number_id} to={outgoing.recipient_phone} body={resp.text}",
                flush=True,
            )
            return {
                "dispatched": False,
                "status_code": resp.status_code,
                "error": resp.text,
            }
        print(
            f"[WHATSAPP SENT OK] phone_number_id={phone_number_id} to={outgoing.recipient_phone}",
            flush=True,
        )
        return {"dispatched": True, "provider_response": resp.json()}


def handle_whatsapp_webhook(
    payload: dict[str, Any],
    hoy: str | None = None,
    media_downloader_fn: Callable[[str], bytes] = default_whatsapp_media_downloader,
    whatsapp_sender_fn: Callable[[WhatsAppOutgoingMessage], Any] = default_whatsapp_message_sender,
    vertex_client: Any | None = None,
) -> dict[str, Any]:
    """Orquesta el flujo de WhatsApp enviando cada sección en un mensaje distinto (RF-501 a RF-505)."""
    effective_hoy = hoy or date.today().isoformat()
    incoming = parse_whatsapp_incoming_event(payload)

    if incoming is None:
        return {"status": "ignored", "reason": "No se encontró un mensaje de imagen o texto procesable."}

    if incoming.message_id:
        if incoming.message_id in _PROCESSED_MESSAGE_IDS:
            return {"status": "duplicate_ignored", "message_id": incoming.message_id}
        _PROCESSED_MESSAGE_IDS.add(incoming.message_id)

    if incoming.message_type == "image" and incoming.media_id_or_url:
        image_bytes = media_downloader_fn(incoming.media_id_or_url)
        pipeline_out = run_full_analysis_pipeline(
            payload=image_bytes,
            hoy=effective_hoy,
            vertex_client=vertex_client,
        )

        if pipeline_out.status_code == 400:
            sections = [format_whatsapp_gate_rejection(pipeline_out.body)]
        elif pipeline_out.status_code == 200 and pipeline_out.diagnosis is not None:
            # Cada sección del dictamen se envía en un mensaje separado de WhatsApp
            sections = format_whatsapp_diagnosis_sections(pipeline_out.diagnosis)
            _SESSION_HISTORY.setdefault(incoming.sender_phone, []).append(
                {"role": "assistant", "content": "\n\n".join(sections)}
            )
        else:
            sections = [
                "⏳ El motor de diagnóstico agronómico está temporalmente saturado. "
                "Por favor reenvíe su imagen en unos momentos."
            ]

        deliveries = []
        for section_text in sections:
            outgoing = WhatsAppOutgoingMessage(
                recipient_phone=incoming.sender_phone,
                text=section_text,
                phone_number_id=incoming.phone_number_id,
            )
            deliveries.append(whatsapp_sender_fn(outgoing))

        return {
            "status": "processed_image",
            "recipient_phone": incoming.sender_phone,
            "pipeline_status_code": pipeline_out.status_code,
            "messages_sent_count": len(sections),
            "reply_sections": sections,
            "reply_text": "\n\n".join(sections),
            "delivery": deliveries,
        }

    if incoming.message_type == "text" and incoming.text_body:
        history = _SESSION_HISTORY.get(incoming.sender_phone, [])
        conv_resp = ask_agronomist_conversation(
            question=incoming.text_body,
            hoy=effective_hoy,
            history=history,
            vertex_client=vertex_client,
        )
        sections = split_whatsapp_conversational_sections(conv_resp.answer)
        if not sections:
            sections = [clean_text_for_whatsapp(conv_resp.answer)]

        _SESSION_HISTORY.setdefault(incoming.sender_phone, []).extend(
            [
                {"role": "user", "content": incoming.text_body},
                {"role": "assistant", "content": "\n\n".join(sections)},
            ]
        )

        deliveries = []
        for section_text in sections:
            outgoing = WhatsAppOutgoingMessage(
                recipient_phone=incoming.sender_phone,
                text=section_text,
                phone_number_id=incoming.phone_number_id,
            )
            deliveries.append(whatsapp_sender_fn(outgoing))

        return {
            "status": "processed_text",
            "recipient_phone": incoming.sender_phone,
            "messages_sent_count": len(sections),
            "reply_sections": sections,
            "reply_text": "\n\n".join(sections),
            "delivery": deliveries,
        }

    return {"status": "ignored", "reason": "Mensaje incompleto."}
