"""Formateadores puros de dictámenes agronómicos y rechazos de compuertas para WhatsApp — Spec 005."""

from __future__ import annotations

import re
from typing import Any

from src.schemas.response import FullDiagnosisResponse


def clean_text_for_whatsapp(text: str) -> str:
    """Limpia el Markdown estándar de Gemini (**negrita**, ### títulos, listas *) al formato limpio de WhatsApp."""
    if not text:
        return ""

    cleaned_lines: list[str] = []
    for raw_line in text.splitlines():
        line = raw_line.rstrip()

        # 1. Convertir encabezados Markdown (### Título) en líneas limpias con emoji y mayúsculas
        heading_match = re.match(r"^\s*#{1,6}\s+(.*)$", line)
        if heading_match:
            title = heading_match.group(1).strip().replace("**", "").replace("*", "")
            cleaned_lines.append(f"\n📌 {title.upper()}")
            continue

        # 2. Convertir viñetas Markdown (* item o - item) en viñetas limpias "• item"
        line = re.sub(r"^\s*[\*\-]\s+", "• ", line)

        # 3. Eliminar dobles asteriscos (**texto**) o asteriscos sueltos que se ven rotos en WhatsApp
        line = re.sub(r"\*\*([^*]+)\*\*", r"\1", line)
        line = line.replace("**", "").replace("__", "").replace("*", "")

        cleaned_lines.append(line)

    result = "\n".join(cleaned_lines)
    result = re.sub(r"\n{3,}", "\n\n", result)
    return result.strip()


def split_whatsapp_conversational_sections(text: str) -> list[str]:
    """Divide una respuesta conversacional en secciones individuales para enviar cada una en un mensaje distinto."""
    if not text or not text.strip():
        return []

    if "---SECCION---" in text:
        raw_parts = text.split("---SECCION---")
    else:
        # Si no trajo el separador explícito pero tiene bloques separados por doble salto de línea largos
        raw_parts = [p for p in re.split(r"\n\s*\n(?=🍇|🧪|🏪|📌)", text) if p.strip()]
        if not raw_parts:
            raw_parts = [text]

    sections = [clean_text_for_whatsapp(part) for part in raw_parts]
    return [sec for sec in sections if sec]


def format_whatsapp_gate_rejection(rejection_body: dict[str, Any]) -> str:
    """Transforma un rechazo de Compuerta Óptica o Botánica en un mensaje claro para WhatsApp (RF-503)."""
    gate = rejection_body.get("gate_failed", "")
    metrics = rejection_body.get("metrics") or {}

    if gate == "optical_gate":
        lap = metrics.get("laplacian_variance", 0.0)
        return (
            "⚠️ FOTO BORROSA O FUERA DE FOCO\n\n"
            f"• Nitidez medida: {lap:.1f} (mínimo requerido: 100.0)\n\n"
            "Por favor acerque la cámara, enfoque bien el haz o envés de la hoja de vid "
            "con buena luz y vuelva a enviar la foto."
        )

    if gate == "botanical_gate":
        exg = metrics.get("exg_mean", 0.0)
        return (
            "⚠️ NO SE DETECTÓ UNA HOJA DE VID\n\n"
            f"• Índice de verdor vegetal (ExG): {exg:.1f} (mínimo requerido: 12.0)\n\n"
            "Por favor encuadre directamente la hoja de la planta evitando enfocar solo tierra, "
            "paredes u otros objetos."
        )

    reason = rejection_body.get("reason", "No se pudo procesar la imagen enviada.")
    return f"⚠️ IMAGEN NO VÁLIDA\n\n{reason}"


def format_whatsapp_diagnosis_sections(
    diagnosis: FullDiagnosisResponse | dict[str, Any],
) -> list[str]:
    """Genera las secciones del dictamen en mensajes separados para WhatsApp (RF-504).

    Sección 1: Diagnóstico fitosanitario, % de daño foliar e info de la enfermedad en Tarija.
    Sección 2: Receta y nombres de productos comerciales en Tarija para mochila de 20 litros.
    Sección 3: Tiendas y zonas agropecuarias en Tarija donde preguntar.
    """
    data = diagnosis.to_dict() if isinstance(diagnosis, FullDiagnosisResponse) else diagnosis
    foliar = data.get("foliar_analysis") or {}
    clinical = data.get("clinical_dictamen") or {}
    recipe = clinical.get("treatment_recipe_20l") or {}
    market = clinical.get("tarija_market_info") or {}

    damage_pct = foliar.get("foliar_damage_percentage", 0.0)
    common_name = clean_text_for_whatsapp(str(clinical.get("pathogen_common_name", "No identificado")))
    sci_name = clean_text_for_whatsapp(str(clinical.get("pathogen_scientific_name", "")))
    severity = clean_text_for_whatsapp(str(clinical.get("severity_level", "Moderado")))
    morphology = clean_text_for_whatsapp(str(clinical.get("morphological_observations", "")))

    product = clean_text_for_whatsapp(str(recipe.get("commercial_product", "")))
    dose_20l = clean_text_for_whatsapp(str(recipe.get("dose_per_20l_backpack", "")))
    notes = clean_text_for_whatsapp(str(recipe.get("application_notes", "")))

    disease_info = clean_text_for_whatsapp(str(market.get("local_disease_info", "")))
    where_to_buy = clean_text_for_whatsapp(str(market.get("where_to_buy_in_tarija", "")))

    msg_1_diagnostico = (
        "🍇 1. DICTAMEN Y ENFERMEDAD EN TARIJA\n"
        "────────────────────\n"
        f"• Diagnóstico: {common_name} ({sci_name})\n"
        f"• Daño foliar medido: {damage_pct:.2f}%\n"
        f"• Nivel de severidad: {severity}\n"
        f"• Observación en la hoja: {morphology}\n"
        f"• Contexto en Tarija: {disease_info}"
    )

    msg_2_receta = (
        "🧪 2. PRODUCTOS EN TARIJA (MOCHILA 20 LITROS)\n"
        "────────────────────\n"
        f"• Productos comerciales: {product}\n"
        f"• Dosis exacta (20 L): {dose_20l}\n"
        f"• Cómo aplicar: {notes}"
    )

    msg_3_tiendas = (
        "🏪 3. DÓNDE PREGUNTAR Y COMPRAR EN TARIJA\n"
        "────────────────────\n"
        f"• Tiendas y zonas recomendadas: {where_to_buy}\n\n"
        "💬 Escríbeme si quieres consultar por otra enfermedad común en Tarija "
        "(Mildiú, Oídio/Ceniza, Botrytis, Antracnosis) o cómo preparar la mezcla."
    )

    return [msg_1_diagnostico, msg_2_receta, msg_3_tiendas]


def format_whatsapp_diagnosis_message(diagnosis: FullDiagnosisResponse | dict[str, Any]) -> str:
    """Une las secciones del dictamen en un solo string para historial o vista consolidada."""
    return "\n\n".join(format_whatsapp_diagnosis_sections(diagnosis))
