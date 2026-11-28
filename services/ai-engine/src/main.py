"""Servidor HTTP FastAPI para Cloud Run: Preprocesamiento, Compuertas, Segmentación, Vertex AI y WhatsApp."""

from __future__ import annotations

import os
from datetime import date
from typing import Any

from fastapi import FastAPI, File, HTTPException, Query, Request, UploadFile
from fastapi.responses import JSONResponse, PlainTextResponse

from src.ai.vertex_client import ask_agronomist_conversation
from src.pipeline.orchestrator import run_full_analysis_pipeline
from src.whatsapp.handler import handle_whatsapp_webhook

app = FastAPI(
    title="CEPAL AI Engine — Motor Fitosanitario Vitícola (Tarija)",
    description=(
        "Diagnóstico multimodal de la vid con preprocesamiento en RAM, compuertas matemáticas "
        "(Laplaciano y Excess Green), segmentación foliar, Gemini 2.5 Flash en Vertex AI y canal WhatsApp offline."
    ),
    version="1.0.0",
)


@app.get("/health")
def health_check() -> dict[str, str]:
    """Endpoint de salud para Google Cloud Run."""
    return {
        "status": "ok",
        "service": "cepal-ai-engine",
        "model": "gemini-2.5-flash",
        "region": "Tarija, Bolivia",
    }


@app.post("/api/v1/analyze")
async def analyze_leaf_endpoint(
    request: Request,
    file: UploadFile | None = File(default=None),
    hoy: str | None = Query(default=None, description="Fecha ISO YYYY-MM-DD para contexto fenológico"),
) -> JSONResponse:
    """Recibe una foto por HTTP POST (multipart/form-data o JSON Base64) y ejecuta todo el pipeline (Spec 001..004)."""
    payload: bytes | str | None = None

    if file is not None:
        payload = await file.read()
    else:
        content_type = request.headers.get("content-type", "").lower()
        if "application/json" in content_type:
            try:
                body = await request.json()
            except Exception as exc:
                raise HTTPException(status_code=400, detail="Cuerpo JSON inválido.") from exc
            payload = body.get("image_base64") or body.get("image")
            if not hoy and body.get("hoy"):
                hoy = str(body["hoy"])
        elif "multipart/form-data" in content_type:
            form = await request.form()
            upload = form.get("file") or form.get("image")
            if upload is not None and hasattr(upload, "read"):
                payload = await upload.read()  # type: ignore[misc]
            elif isinstance(upload, str):
                payload = upload

    if payload is None:
        return JSONResponse(
            status_code=400,
            content={
                "status": "rejected",
                "gate_failed": "payload_validation",
                "reason": "Debe enviar una imagen en formato multipart/form-data ('file') o JSON ('image_base64').",
            },
        )

    vertex_client: Any = getattr(request.app.state, "vertex_client", None)
    output = run_full_analysis_pipeline(
        payload=payload,
        hoy=hoy or date.today().isoformat(),
        vertex_client=vertex_client,
    )
    return JSONResponse(status_code=output.status_code, content=output.body)


@app.post("/api/v1/chat")
async def chat_agronomist_endpoint(request: Request) -> JSONResponse:
    """Endpoint conversacional agronómico contextualizado para Tarija con Gemini 2.5 Flash (RF-306)."""
    try:
        body = await request.json()
    except Exception:
        return JSONResponse(
            status_code=400,
            content={"status": "error", "reason": "Se esperaba un cuerpo JSON válido."},
        )

    question = str(body.get("question", "")).strip()
    if not question:
        return JSONResponse(
            status_code=400,
            content={"status": "error", "reason": "El campo 'question' es obligatorio."},
        )

    hoy = str(body.get("hoy") or date.today().isoformat())
    history = body.get("history") or []
    vertex_client: Any = getattr(request.app.state, "vertex_client", None)

    resp = ask_agronomist_conversation(
        question=question,
        hoy=hoy,
        history=history,
        vertex_client=vertex_client,
    )
    return JSONResponse(status_code=200, content=resp.to_dict())


@app.get("/webhook/whatsapp")
def verify_whatsapp_webhook(
    hub_mode: str | None = Query(default=None, alias="hub.mode"),
    hub_verify_token: str | None = Query(default=None, alias="hub.verify_token"),
    hub_challenge: str | None = Query(default=None, alias="hub.challenge"),
) -> PlainTextResponse:
    """Verificación del webhook de Meta WhatsApp Cloud API (RF-501)."""
    expected_token = os.environ.get("WHATSAPP_VERIFY_TOKEN", "cepal-tarija-verify-token")
    if hub_mode == "subscribe" and hub_verify_token == expected_token and hub_challenge is not None:
        return PlainTextResponse(content=hub_challenge, status_code=200)
    return PlainTextResponse(content="Token de verificación inválido", status_code=403)


@app.post("/webhook/whatsapp")
async def receive_whatsapp_webhook(request: Request) -> JSONResponse:
    """Recibe fotos y mensajes enviados por WhatsApp (modo offline en campo) y responde con la IA (Spec 005)."""
    try:
        payload = await request.json()
    except Exception:
        return JSONResponse(
            status_code=400,
            content={"status": "error", "reason": "Payload de webhook inválido."},
        )

    vertex_client: Any = getattr(request.app.state, "vertex_client", None)
    media_downloader = getattr(request.app.state, "whatsapp_media_downloader", None)
    whatsapp_sender = getattr(request.app.state, "whatsapp_sender", None)

    kwargs: dict[str, Any] = {"payload": payload, "vertex_client": vertex_client}
    if media_downloader is not None:
        kwargs["media_downloader_fn"] = media_downloader
    if whatsapp_sender is not None:
        kwargs["whatsapp_sender_fn"] = whatsapp_sender

    result = handle_whatsapp_webhook(**kwargs)
    return JSONResponse(status_code=200, content=result)
