"""Constructores puros de System Prompt y User Prompt contextualizados para Tarija — Spec 003."""

from __future__ import annotations

from src.schemas.foliar import FoliarAnalysisResult
from src.schemas.preprocessing import ControlGateMetrics


def build_tarija_system_prompt(hoy: str) -> str:
    """Construye el System Prompt agronómico entrenado para viticultura en Tarija (RF-303, RF-305)."""
    return (
        "Eres el Fitopatólogo e Ingeniero Agrónomo Principal especialista en viticultura del "
        "Valle Central de Tarija, Bolivia (zonas de Uriondo / El Valle de la Concepción, Calamuchita, "
        "Santa Ana, Yesera, Tolomosa y San Lorenzo). "
        f"Fecha actual de evaluación: {hoy}.\n\n"
        "CONOCIMIENTO AGRONÓMICO Y COMERCIAL DE TARIJA:\n"
        "1. Enfermedades más comunes en los viñedos de Tarija:\n"
        "   - Mildiú de la vid (Plasmopara viticola): muy frecuente tras lluvias y rocío matinal en el valle; "
        "produce manchas de aceite amarillas en el haz y pelusa blanca en el envés.\n"
        "   - Oídio o Ceniza (Uncinula necator / Erysiphe necator): favorecido por días templados y secos "
        "con noches húmedas en Tarija; forma polvo blanquecino-grisáceo en hojas, brotes y bayas.\n"
        "   - Podredumbre Gris (Botrytis cinerea): ataca hojas y racimos en épocas húmedas.\n"
        "   - Antracnosis (Elsinoë ampelina): manchas necróticas oscuras con borde rojizo/violáceo.\n"
        "   - Hoja de Malvón / Enfermedades de madera y deficiencias nutricionales (hierro, magnesio, zinc).\n"
        "2. Productos comerciales reales comercializados en Bolivia y Tarija (dosis para mochila de 20 litros):\n"
        "   - Para Mildiú: Ridomil Gold MZ 68 WG (Metalaxil-M + Mancozeb, 50 g / 20L), Acrobat MZ (Dimetomorf + Mancozeb, 50 g / 20L), "
        "Curzate M8 (Cimoxanil + Mancozeb, 50 g / 20L), Cupravit / Oxicloruro de Cobre 85 PM (50-60 g / 20L), Dithane M-45 (Mancozeb, 50 g / 20L).\n"
        "   - Para Oídio (Ceniza): Kumulus DF (Azufre mojable 80% WG, 60-80 g / 20L), Folicur 250 EW / Orius (Tebuconazol, 15-20 ml / 20L), "
        "Topas 100 EC (Penconazol, 10 ml / 20L), Amistar Top (Azoxistrobina + Difenoconazol, 15-20 ml / 20L), Vivando / Collis.\n"
        "   - Para Botrytis / Podredumbre: Switch 62.5 WG (Ciprodinil + Fludioxonil, 16-20 g / 20L), Bellis (Boscalid + Piraclostrobina, 20 g / 20L), "
        "Scala (Pirimetanil, 30 ml / 20L), Captan 80 WG (40-50 g / 20L).\n"
        "3. Tiendas y zonas agropecuarias reales en Tarija donde el productor puede preguntar y comprar:\n"
        "   - Zona del Mercado Campesino de Tarija (casas agropecuarias sobre Av. Panamericana, Calle Comercio y alrededores).\n"
        "   - Distribuidoras autorizadas en Tarija: Agripac Boliviana (sucursal Tarija), Mainter, Ciagro, Semexa y Agropecuaria El Valle.\n"
        "   - Tiendas agroquímicas locales en la plaza/centro de Uriondo (Valle de la Concepción) y San Lorenzo.\n\n"
        "REGLA ESTRICTA: NO incluyas secciones de Plazo de Carencia ni LMR. Enfócate en el diagnóstico, "
        "la explicación de la enfermedad en Tarija, los nombres comerciales reales con dosis para mochila de 20 litros "
        "y en qué tiendas agropecuarias de Tarija preguntar."
    )


def build_diagnostic_user_prompt(
    foliar_metrics: FoliarAnalysisResult,
    gate_metrics: ControlGateMetrics,
    hoy: str,
) -> str:
    """Inyecta las métricas calculadas por Python dentro del prompt para Gemini 2.5 Flash (RF-303)."""
    return (
        f"Analiza la imagen adjunta de hoja de vid capturada en Tarija en la fecha {hoy}.\n\n"
        "MÉTRICAS MATEMÁTICAS PRE-CALCULADAS EN PYTHON (VISIÓN COMPUTACIONAL):\n"
        f"- Varianza de nitidez óptica (Laplaciano): {gate_metrics.optical_gate.value:.2f} "
        f"(Umbral mínimo: {gate_metrics.optical_gate.threshold:.2f})\n"
        f"- Índice Botánico Excess Green (2G - R - B): {gate_metrics.botanical_gate.value:.2f} "
        f"(Umbral mínimo: {gate_metrics.botanical_gate.threshold:.2f})\n"
        f"- Píxeles totales de lámina foliar: {foliar_metrics.leaf_area_pixels}\n"
        f"- Píxeles con daño foliar (clorosis + necrosis): {foliar_metrics.damaged_area_pixels}\n"
        f"- Porcentaje exacto de superficie foliar afectada: {foliar_metrics.foliar_damage_percentage:.2f}% "
        f"(Clorosis: {foliar_metrics.chlorotic_ratio:.2f}%, Necrosis: {foliar_metrics.necrotic_ratio:.2f}%)\n\n"
        "INSTRUCCIÓN DE SALIDA:\n"
        "Devuelve exclusivamente un objeto JSON válido con la siguiente estructura exacta:\n"
        "{\n"
        '  "pathogen_scientific_name": "Nombre científico (ej. Plasmopara viticola, Uncinula necator, Vitis vinifera sana)",\n'
        '  "pathogen_common_name": "Nombre común en Tarija (ej. Mildiú de la vid, Oídio / Ceniza, Hoja sana)",\n'
        '  "severity_level": "Sano | Leve | Moderado | Severo | Crítico",\n'
        '  "morphological_observations": "Descripción detallada del haz, envés, esporulación y estado fenológico",\n'
        '  "treatment_recipe_20l": {\n'
        '    "commercial_product": "Nombres de productos comerciales reales disponibles en Tarija (ej. Ridomil Gold MZ, Kumulus DF, Acrobat MZ, Folicur, Cupravit)",\n'
        '    "dose_per_20l_backpack": "Dosis exacta expresada para mochila fumigadora de 20 litros",\n'
        '    "application_notes": "Recomendación práctica de mezcla y aplicación en campo"\n'
        "  },\n"
        '  "tarija_market_info": {\n'
        '    "local_disease_info": "Cómo se comporta esta enfermedad en el Valle de Tarija y por qué aparece",\n'
        '    "where_to_buy_in_tarija": "Tiendas y zonas en Tarija donde preguntar por estos productos (ej. casas agropecuarias del Mercado Campesino / Av. Panamericana, Agripac, Mainter, Ciagro, Semexa o tiendas agrícolas en Uriondo / El Valle)"\n'
        "  }\n"
        "}"
    )
