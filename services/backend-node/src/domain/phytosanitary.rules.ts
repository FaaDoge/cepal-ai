import { RiskLevelType } from '../config/prisma';
import { BadRequestError } from '../utils/errors';

export type RiskLevelSpanishLabel = 'Bajo' | 'Medio' | 'Alto' | 'Crítico';

const RISK_TO_SPANISH: Record<RiskLevelType, RiskLevelSpanishLabel> = {
  LOW: 'Bajo',
  MEDIUM: 'Medio',
  HIGH: 'Alto',
  CRITICAL: 'Crítico'
};

const INPUT_TO_RISK: Record<string, RiskLevelType> = {
  low: 'LOW',
  bajo: 'LOW',
  sano: 'LOW',
  medium: 'MEDIUM',
  medio: 'MEDIUM',
  moderado: 'MEDIUM',
  high: 'HIGH',
  alto: 'HIGH',
  critical: 'CRITICAL',
  critico: 'CRITICAL',
  crítico: 'CRITICAL'
};

/**
 * RF-05: Convierte un nivel de riesgo recibido en español o inglés hacia el enum técnico RiskLevel.
 */
export function parseRiskLevelInput(input: string): RiskLevelType {
  const normalized = input.trim().toLowerCase();
  const mapped = INPUT_TO_RISK[normalized];
  if (!mapped) {
    throw new BadRequestError(
      `Nivel de riesgo inválido "${input}". Valores permitidos: Bajo, Medio, Alto, Crítico`
    );
  }
  return mapped;
}

/**
 * Mapea el código de nivel de riesgo a su etiqueta en español para las vistas de Historial.
 */
export function mapRiskLevelToSpanish(level: RiskLevelType): RiskLevelSpanishLabel {
  return RISK_TO_SPANISH[level];
}

/**
 * RF-04: Valida que el porcentaje de confianza esté en [0, 100] y redondea a 2 decimales.
 */
export function normalizeConfidencePct(value: number): number {
  if (typeof value !== 'number' || Number.isNaN(value) || value < 0 || value > 100) {
    throw new BadRequestError(
      'El porcentaje de confianza del diagnóstico debe estar entre 0 y 100'
    );
  }
  return Math.round(value * 100) / 100;
}

/**
 * Construye un dictamen técnico por defecto en español cuando el payload no especifica verdict.
 */
export function buildDefaultVerdict(
  diseaseName: string,
  riskLevel: RiskLevelType,
  confidencePct: number
): string {
  const cleanDisease = diseaseName.trim();
  const label = mapRiskLevelToSpanish(riskLevel);
  return `Detección de ${cleanDisease} con ${confidencePct}% de confianza. Nivel de riesgo ${label}.`;
}
