import crypto from 'crypto';

export interface LotDraftInput {
  clientId: string;
  name: string;
}

/**
 * RF-10: Normaliza nombres de zonas/cuarteles y lotes eliminando espacios laterales y múltiples.
 */
export function normalizeEntityName(rawName: string): string {
  return rawName.trim().replace(/\s+/g, ' ');
}

/**
 * Genera un UUID v4 válido de manera determinística a partir de un UUID semilla y un sufijo.
 */
export function deriveDeterministicUuid(seedUuid: string, suffix: string): string {
  const hash = crypto.createHash('sha256').update(`${seedUuid}:${suffix}`).digest('hex');
  return [
    hash.slice(0, 8),
    hash.slice(8, 12),
    '4' + hash.slice(13, 16),
    '8' + hash.slice(17, 20),
    hash.slice(20, 32)
  ].join('-');
}

/**
 * RF-11 / RF-16: Garantiza que toda zona tenga al menos un lote operativo ("Lote 1") si no se especifican lotes.
 */
export function ensureDefaultLots(
  zoneClientId: string,
  lots?: LotDraftInput[]
): LotDraftInput[] {
  if (!lots || lots.length === 0) {
    return [
      {
        clientId: deriveDeterministicUuid(zoneClientId, 'default-lot-1'),
        name: 'Lote 1'
      }
    ];
  }

  return lots.map((lot) => ({
    clientId: lot.clientId,
    name: normalizeEntityName(lot.name)
  }));
}

/**
 * RF-13: Detecta si un nombre de zona ya existe en la lista de zonas activas del mismo agricultor.
 */
export function hasDuplicateZoneName(existingNames: string[], candidateName: string): boolean {
  const normalizedCandidate = normalizeEntityName(candidateName).toLowerCase();
  return existingNames.some(
    (name) => normalizeEntityName(name).toLowerCase() === normalizedCandidate
  );
}
