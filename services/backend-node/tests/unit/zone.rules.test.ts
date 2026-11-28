import { describe, it, expect } from 'vitest';
import {
  normalizeEntityName,
  deriveDeterministicUuid,
  ensureDefaultLots,
  hasDuplicateZoneName
} from '../../src/domain/zone.rules';

describe('Dominio Zonas y Lotes - Funciones Puras (zone.rules)', () => {
  it('RF-10: normaliza nombres de cuarteles y lotes colapsando espacios redundantes', () => {
    expect(normalizeEntityName('  Cuartel   Norte - Cabernet  ')).toBe('Cuartel Norte - Cabernet');
    expect(normalizeEntityName('Lote   2 ')).toBe('Lote 2');
  });

  it('RF-11 / RF-16: genera automáticamente "Lote 1" con UUID determinístico si no se envían lotes', () => {
    const zoneClientId = '11111111-2222-4333-8444-555555555555';
    const lots = ensureDefaultLots(zoneClientId, undefined);
    expect(lots).toHaveLength(1);
    expect(lots[0].name).toBe('Lote 1');
    expect(lots[0].clientId).toMatch(
      /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i
    );

    // Determinismo: misma entrada produce el mismo UUID de lote por defecto
    const lotsRepeat = ensureDefaultLots(zoneClientId, []);
    expect(lotsRepeat[0].clientId).toBe(lots[0].clientId);
  });

  it('RF-10: conserva los lotes explícitos si el agricultor los proporciona', () => {
    const zoneClientId = '11111111-2222-4333-8444-555555555555';
    const explicitLots = [
      { clientId: '22222222-2222-4333-8444-555555555555', name: '  Lote   2 ' }
    ];
    const lots = ensureDefaultLots(zoneClientId, explicitLots);
    expect(lots).toHaveLength(1);
    expect(lots[0].name).toBe('Lote 2');
    expect(lots[0].clientId).toBe('22222222-2222-4333-8444-555555555555');
  });

  it('RF-13: detecta colisión de nombres de zona sin importar mayúsculas o espacios extras', () => {
    const existing = ['Cuartel Norte', 'Cuartel Sur'];
    expect(hasDuplicateZoneName(existing, '  cuartel   norte ')).toBe(true);
    expect(hasDuplicateZoneName(existing, 'Cuartel Este')).toBe(false);
  });

  it('genera UUIDs determinísticos distintos para semillas distintas', () => {
    const u1 = deriveDeterministicUuid('11111111-2222-4333-8444-555555555555', 'default-lot-1');
    const u2 = deriveDeterministicUuid('99999999-2222-4333-8444-555555555555', 'default-lot-1');
    expect(u1).not.toBe(u2);
  });
});
