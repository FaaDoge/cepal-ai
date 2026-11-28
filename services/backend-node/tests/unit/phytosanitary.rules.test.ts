import { describe, it, expect } from 'vitest';
import {
  buildDefaultVerdict,
  mapRiskLevelToSpanish,
  normalizeConfidencePct,
  parseRiskLevelInput
} from '../../src/domain/phytosanitary.rules';

describe('Dominio Fitosanitario - Funciones Puras (phytosanitary.rules)', () => {
  it('RF-05: parsea niveles de riesgo tanto en español (con o sin tilde) como en inglés', () => {
    expect(parseRiskLevelInput('Bajo')).toBe('LOW');
    expect(parseRiskLevelInput('LOW')).toBe('LOW');
    expect(parseRiskLevelInput('Medio')).toBe('MEDIUM');
    expect(parseRiskLevelInput('Alto')).toBe('HIGH');
    expect(parseRiskLevelInput('Crítico')).toBe('CRITICAL');
    expect(parseRiskLevelInput('critico')).toBe('CRITICAL');
    expect(parseRiskLevelInput('CRITICAL')).toBe('CRITICAL');
  });

  it('RF-05: rechaza niveles de riesgo desconocidos con mensaje en español', () => {
    expect(() => parseRiskLevelInput('Extremo')).toThrow(/nivel de riesgo inválido/i);
  });

  it('mapea el enum RiskLevel a etiquetas en español para las vistas de Historial', () => {
    expect(mapRiskLevelToSpanish('LOW')).toBe('Bajo');
    expect(mapRiskLevelToSpanish('MEDIUM')).toBe('Medio');
    expect(mapRiskLevelToSpanish('HIGH')).toBe('Alto');
    expect(mapRiskLevelToSpanish('CRITICAL')).toBe('Crítico');
  });

  it('RF-04: normaliza y valida el porcentaje de confianza en rango [0, 100]', () => {
    expect(normalizeConfidencePct(0)).toBe(0);
    expect(normalizeConfidencePct(100)).toBe(100);
    expect(normalizeConfidencePct(94.756)).toBe(94.76);
    expect(() => normalizeConfidencePct(-0.1)).toThrow(/entre 0 y 100/i);
    expect(() => normalizeConfidencePct(100.5)).toThrow(/entre 0 y 100/i);
  });

  it('construye un dictamen técnico por defecto en español si el payload no incluye verdict', () => {
    const verdict = buildDefaultVerdict('Oídio', 'HIGH', 92.5);
    expect(verdict).toBe(
      'Detección de Oídio con 92.5% de confianza. Nivel de riesgo Alto.'
    );
  });
});
