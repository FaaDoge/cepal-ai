"""Esquemas tipados para el Dictamen Clínico Agronómico en Tarija y Conversación (Spec 003)."""

from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any, Literal

SeverityLevel = Literal["Sano", "Leve", "Moderado", "Severo", "Crítico"]


@dataclass(frozen=True)
class TreatmentRecipe20L:
    """Receta comercial en Tarija con dosis exacta para mochila fumigadora de 20 litros (RF-305)."""

    commercial_product: str
    dose_per_20l_backpack: str
    application_notes: str

    def __post_init__(self) -> None:
        if not self.commercial_product.strip():
            raise ValueError("El producto comercial no puede estar vacío.")
        if "20" not in self.dose_per_20l_backpack:
            raise ValueError(
                "La dosis debe estar explícitamente calibrada para mochila fumigadora de 20 litros."
            )

    def to_dict(self) -> dict[str, str]:
        return {
            "commercial_product": self.commercial_product,
            "dose_per_20l_backpack": self.dose_per_20l_backpack,
            "application_notes": self.application_notes,
        }


@dataclass(frozen=True)
class TarijaMarketInfo:
    """Información local de Tarija: contexto de la enfermedad en el valle y tiendas donde consultar."""

    local_disease_info: str
    where_to_buy_in_tarija: str

    def __post_init__(self) -> None:
        if not self.local_disease_info.strip():
            raise ValueError("La información local de la enfermedad en Tarija es obligatoria.")
        if not self.where_to_buy_in_tarija.strip():
            raise ValueError("La referencia de tiendas agropecuarias en Tarija es obligatoria.")

    def to_dict(self) -> dict[str, str]:
        return {
            "local_disease_info": self.local_disease_info,
            "where_to_buy_in_tarija": self.where_to_buy_in_tarija,
        }


@dataclass(frozen=True)
class ClinicalDictamen:
    """Dictamen Clínico Completo emitido por Gemini 2.5 Flash para viticultura en Tarija (RF-304, RF-305)."""

    pathogen_scientific_name: str
    pathogen_common_name: str
    severity_level: SeverityLevel
    morphological_observations: str
    treatment_recipe_20l: TreatmentRecipe20L
    tarija_market_info: TarijaMarketInfo

    def __post_init__(self) -> None:
        valid_severities = {"Sano", "Leve", "Moderado", "Severo", "Crítico"}
        if self.severity_level not in valid_severities:
            raise ValueError(f"Nivel de severidad inválido: {self.severity_level}")
        if not self.pathogen_scientific_name.strip() or not self.pathogen_common_name.strip():
            raise ValueError("El nombre científico y común del patógeno son obligatorios.")

    def to_dict(self) -> dict[str, Any]:
        return {
            "pathogen_scientific_name": self.pathogen_scientific_name,
            "pathogen_common_name": self.pathogen_common_name,
            "severity_level": self.severity_level,
            "morphological_observations": self.morphological_observations,
            "treatment_recipe_20l": self.treatment_recipe_20l.to_dict(),
            "tarija_market_info": self.tarija_market_info.to_dict(),
        }


@dataclass(frozen=True)
class ConversationalRequest:
    """Consulta conversacional agronómica de seguimiento (RF-306)."""

    question: str
    session_id: str = "default"
    history: list[dict[str, str]] = field(default_factory=list)


@dataclass(frozen=True)
class ConversationalResponse:
    """Respuesta conversacional emitida por Gemini 2.5 Flash con contexto de Tarija."""

    answer: str
    region: str = "Tarija, Bolivia"
    model: str = "gemini-2.5-flash"

    def to_dict(self) -> dict[str, str]:
        return {
            "status": "success",
            "region": self.region,
            "model": self.model,
            "answer": self.answer,
        }
