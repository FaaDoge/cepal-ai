import { describe, it, expect } from 'vitest';
import {
  mapStatusToSpanishLabel,
  parseIrrigationStatusInput,
  validateCompletionRequirements,
  validateStateTransition
} from '../../src/domain/irrigation.rules';

describe('Dominio Riegos - Funciones Puras (irrigation.rules)', () => {
  it('mapea estados internos a etiquetas oficiales en español (PB-18)', () => {
    expect(mapStatusToSpanishLabel('SCHEDULED')).toBe('Programado');
    expect(mapStatusToSpanishLabel('ACTIVE')).toBe('Activo');
    expect(mapStatusToSpanishLabel('PAUSED')).toBe('En pausa');
    expect(mapStatusToSpanishLabel('COMPLETED')).toBe('Finalizado');
  });

  it('parsea entradas de estado en español o inglés hacia el enum técnico', () => {
    expect(parseIrrigationStatusInput('Programado')).toBe('SCHEDULED');
    expect(parseIrrigationStatusInput('Activo')).toBe('ACTIVE');
    expect(parseIrrigationStatusInput('En pausa')).toBe('PAUSED');
    expect(parseIrrigationStatusInput('Finalizado')).toBe('COMPLETED');
    expect(parseIrrigationStatusInput('ACTIVE')).toBe('ACTIVE');
  });

  it('RF-05 / RF-06 / RF-08: permite transiciones válidas en la máquina de estados', () => {
    expect(validateStateTransition('SCHEDULED', 'START')).toBe('ACTIVE');
    expect(validateStateTransition('PAUSED', 'START')).toBe('ACTIVE');
    expect(validateStateTransition('ACTIVE', 'PAUSE')).toBe('PAUSED');
    expect(validateStateTransition('ACTIVE', 'COMPLETE')).toBe('COMPLETED');
    expect(validateStateTransition('PAUSED', 'COMPLETE')).toBe('COMPLETED');
  });

  it('RF-11: bloquea cualquier transición sobre un turno Finalizado (inmutabilidad histórica)', () => {
    expect(() => validateStateTransition('COMPLETED', 'START')).toThrow(/inmutable/i);
    expect(() => validateStateTransition('COMPLETED', 'PAUSE')).toThrow(/inmutable/i);
    expect(() => validateStateTransition('COMPLETED', 'COMPLETE')).toThrow(/inmutable/i);
  });

  it('RF-07: rechaza pausar un turno que aún está Programado', () => {
    expect(() => validateStateTransition('SCHEDULED', 'PAUSE')).toThrow(
      /solo se puede pausar un turno de riego que esté activo/i
    );
  });

  it('RF-09 / RF-10: exige lámina de riego en mm > 0 y coherencia temporal al finalizar', () => {
    expect(() => validateCompletionRequirements(undefined, null, null)).toThrow(
      /lámina de riego en milímetros/i
    );
    expect(() => validateCompletionRequirements(0, null, null)).toThrow(
      /mayor a 0/i
    );
    expect(() => validateCompletionRequirements(-10, null, null)).toThrow(
      /mayor a 0/i
    );

    const start = new Date('2026-11-28T10:00:00.000Z');
    const badEnd = new Date('2026-11-28T09:00:00.000Z');
    expect(() => validateCompletionRequirements(25.5, start, badEnd)).toThrow(
      /anterior a la fecha de inicio/i
    );

    const goodEnd = new Date('2026-11-28T12:00:00.000Z');
    expect(() => validateCompletionRequirements(25.5, start, goodEnd)).not.toThrow();
  });
});
