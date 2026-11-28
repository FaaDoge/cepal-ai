"""Cliente de integración con Vertex AI (Gemini 2.5 Flash) — Spec 003."""

from __future__ import annotations

import json
import os
from pathlib import Path
from typing import Any

from src.ai.prompts import build_diagnostic_user_prompt, build_tarija_system_prompt
from src.schemas.clinical import (
    ClinicalDictamen,
    ConversationalResponse,
    TarijaMarketInfo,
    TreatmentRecipe20L,
)
from src.schemas.foliar import FoliarAnalysisResult
from src.schemas.preprocessing import ControlGateMetrics

DEFAULT_GCP_PROJECT_ID = "minecraft-hardcore-508002"
DEFAULT_GCP_LOCATION = "us-central1"
DEFAULT_GEMINI_MODEL = "gemini-2.5-flash"
DEFAULT_CREDENTIALS_PATH = (
    Path(__file__).resolve().parents[2] / "gcp-credentials.json"
)


def configure_gcp_credentials(credentials_path: Path | str | None = None) -> tuple[str, str]:
    """Configura automáticamente las credenciales de Google Cloud / Cloud Run (RF-301)."""
    target_path = Path(credentials_path) if credentials_path else DEFAULT_CREDENTIALS_PATH
    project_id = os.environ.get("GCP_PROJECT_ID", DEFAULT_GCP_PROJECT_ID)
    location = os.environ.get("GCP_LOCATION", DEFAULT_GCP_LOCATION)

    if target_path.is_file():
        os.environ.setdefault("GOOGLE_APPLICATION_CREDENTIALS", str(target_path))
        try:
            data = json.loads(target_path.read_text(encoding="utf-8"))
            if data.get("project_id"):
                project_id = str(data["project_id"])
        except (OSError, ValueError):
            pass

    return project_id, location


def pack_image_part(jpeg_bytes: bytes, mime_type: str = "image/jpeg") -> Any:
    """Empaqueta los bytes optimizados de la imagen como types.Part.from_bytes (RF-302)."""
    if not jpeg_bytes:
        raise ValueError("Los bytes JPEG para empaquetar en Vertex AI no pueden estar vacíos.")

    try:
        from google.genai import types

        return types.Part.from_bytes(data=jpeg_bytes, mime_type=mime_type)
    except ImportError:  # pragma: no cover
        return {"mime_type": mime_type, "data": jpeg_bytes}


def _normalize_severity_level(raw_sev: Any) -> Any:
    """Normaliza variaciones de género/acento devueltas por Gemini al Literal SeverityLevel."""
    s = str(raw_sev or "").strip().lower()
    if s in ("sano", "sana", "ninguno", "ninguna", "saludable", "0", "sin daño"):
        return "Sano"
    if s in ("leve", "bajo", "baja", "ligero", "ligera"):
        return "Leve"
    if s in ("moderado", "moderada", "medio", "media", "intermedio", "intermedia"):
        return "Moderado"
    if s in ("severo", "severa", "alto", "alta", "grave"):
        return "Severo"
    if s in ("crítico", "critico", "crítica", "critica", "muy alto", "muy severo"):
        return "Crítico"
    return "Moderado"


def parse_clinical_dictamen(raw_text: str) -> ClinicalDictamen:
    """Parsea y valida la respuesta JSON de Gemini 2.5 Flash en un ClinicalDictamen tipado (RF-304, RF-305)."""
    cleaned = raw_text.strip()
    if cleaned.startswith("```"):
        lines = cleaned.splitlines()
        if lines and lines[0].startswith("```"):
            lines = lines[1:]
        if lines and lines[-1].startswith("```"):
            lines = lines[:-1]
        cleaned = "\n".join(lines).strip()

    try:
        payload = json.loads(cleaned)
    except json.JSONDecodeError as exc:
        raise ValueError(f"La respuesta de Vertex AI no es un JSON válido: {exc}") from exc

    recipe_raw = payload.get("treatment_recipe_20l") or {}
    market_raw = payload.get("tarija_market_info") or {}

    product_str = str(recipe_raw.get("commercial_product") or "").strip()
    if not product_str:
        product_str = "Oxicloruro de Cobre (Cupravit) o Azufre Mojable (Kumulus DF) preventivo"

    dose_str = str(recipe_raw.get("dose_per_20l_backpack") or "").strip()
    if not dose_str:
        dose_str = "0 g por mochila fumigadora de 20 litros (sin aplicación curativa)"
    elif "20" not in dose_str:
        dose_str = f"{dose_str} (calibrado para mochila de 20 litros)"

    notes_str = str(recipe_raw.get("application_notes") or "").strip()
    if not notes_str:
        notes_str = "Aplicar temprano por la mañana o al atardecer cubriendo haz y envés."

    disease_info_str = str(market_raw.get("local_disease_info") or "").strip()
    if not disease_info_str:
        disease_info_str = (
            "En el Valle Central de Tarija las enfermedades más frecuentes son Mildiú "
            "(tras lluvias), Oídio/Ceniza (días secos y templados) y Podredumbre gris."
        )

    stores_str = str(market_raw.get("where_to_buy_in_tarija") or "").strip()
    if not stores_str:
        stores_str = (
            "Puedes consultar en casas agropecuarias de la zona del Mercado Campesino de Tarija "
            "(Av. Panamericana), Agripac Boliviana, Mainter, Ciagro, Semexa o agroquímicas en Uriondo (El Valle)."
        )

    sci_name = str(payload.get("pathogen_scientific_name") or "").strip() or "Vitis vinifera"
    common_name = str(payload.get("pathogen_common_name") or "").strip() or "Evaluación foliar de vid"

    recipe = TreatmentRecipe20L(
        commercial_product=product_str,
        dose_per_20l_backpack=dose_str,
        application_notes=notes_str,
    )
    market_info = TarijaMarketInfo(
        local_disease_info=disease_info_str,
        where_to_buy_in_tarija=stores_str,
    )

    return ClinicalDictamen(
        pathogen_scientific_name=sci_name,
        pathogen_common_name=common_name,
        severity_level=_normalize_severity_level(payload.get("severity_level")),
        morphological_observations=str(
            payload.get("morphological_observations") or "Hoja de vid evaluada."
        ),
        treatment_recipe_20l=recipe,
        tarija_market_info=market_info,
    )


def create_vertex_genai_client(credentials_path: Path | str | None = None) -> Any:
    """Crea el cliente oficial google.genai autenticado contra Vertex AI (RF-301)."""
    project_id, location = configure_gcp_credentials(credentials_path)
    from google import genai

    return genai.Client(vertexai=True, project=project_id, location=location)


def diagnose_leaf_with_vertex(
    jpeg_bytes: bytes,
    foliar_metrics: FoliarAnalysisResult,
    gate_metrics: ControlGateMetrics,
    hoy: str,
    vertex_client: Any | None = None,
    model_id: str = DEFAULT_GEMINI_MODEL,
) -> ClinicalDictamen:
    """Ejecuta la inferencia multimodal en Vertex AI con Gemini 2.5 Flash (RF-301 a RF-305)."""
    client = vertex_client if vertex_client is not None else create_vertex_genai_client()
    image_part = pack_image_part(jpeg_bytes, mime_type="image/jpeg")
    system_prompt = build_tarija_system_prompt(hoy=hoy)
    user_prompt = build_diagnostic_user_prompt(
        foliar_metrics=foliar_metrics,
        gate_metrics=gate_metrics,
        hoy=hoy,
    )

    try:
        from google.genai import types

        config: Any = types.GenerateContentConfig(
            system_instruction=system_prompt,
            response_mime_type="application/json",
            temperature=0.2,
        )
    except ImportError:  # pragma: no cover
        config = {
            "system_instruction": system_prompt,
            "response_mime_type": "application/json",
            "temperature": 0.2,
        }

    response = client.models.generate_content(
        model=model_id,
        contents=[image_part, user_prompt],
        config=config,
    )
    return parse_clinical_dictamen(response.text)


def ask_agronomist_conversation(
    question: str,
    hoy: str,
    history: list[dict[str, str]] | None = None,
    vertex_client: Any | None = None,
    model_id: str = DEFAULT_GEMINI_MODEL,
) -> ConversationalResponse:
    """Responde consultas conversacionales del viticultor usando Gemini 2.5 Flash en Vertex AI (RF-306)."""
    if not question.strip():
        raise ValueError("La consulta conversacional no puede estar vacía.")

    client = vertex_client if vertex_client is not None else create_vertex_genai_client()
    system_prompt = build_tarija_system_prompt(hoy=hoy)

    formatted_history = ""
    if history:
        turns = [f"{item.get('role', 'usuario')}: {item.get('content', '')}" for item in history]
        formatted_history = "HISTORIAL RECIENTE:\n" + "\n".join(turns) + "\n\n"

    prompt = (
        f"{formatted_history}"
        f"CONSULTA DEL VITICULTOR EN TARIJA: {question.strip()}\n"
        "INSTRUCCIONES DE FORMATO PARA WHATSAPP:\n"
        "- Responde en español, directo, claro y enfocado en Tarija.\n"
        "- NO menciones Plazos de Carencia ni LMR.\n"
        "- Menciona nombres comerciales de productos reales que se venden en Tarija (con dosis para mochila de 20 litros), "
        "información de las enfermedades más comunes en Tarija y tiendas agropecuarias locales donde preguntar "
        "(Mercado Campesino / Av. Panamericana, Agripac, Mainter, Ciagro, Semexa, Uriondo).\n"
        "- NO uses asteriscos de Markdown (** ni *) ni almohadillas (###).\n"
        "- Si tu respuesta tiene varias secciones (ej. Diagnóstico/Enfermedad, Productos/Dosis 20L, Tiendas en Tarija), "
        "sepáralas con la marca exacta '---SECCION---' en una línea sola para enviarlas en mensajes separados de WhatsApp."
    )

    try:
        from google.genai import types

        config: Any = types.GenerateContentConfig(
            system_instruction=system_prompt,
            temperature=0.3,
        )
    except ImportError:  # pragma: no cover
        config = {"system_instruction": system_prompt, "temperature": 0.3}

    response = client.models.generate_content(
        model=model_id,
        contents=[prompt],
        config=config,
    )
    return ConversationalResponse(answer=str(response.text).strip(), model=model_id)
