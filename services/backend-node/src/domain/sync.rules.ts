import { BadRequestError } from '../utils/errors';

export type SyncItemStatus =
  | 'created'
  | 'updated'
  | 'idempotent_already_synced'
  | 'failed';

export interface SyncItemResult {
  clientId: string;
  serverId: string | null;
  status: SyncItemStatus;
  error?: string;
}

export interface SyncSummary {
  totalReceived: number;
  createdCount: number;
  updatedCount: number;
  alreadySyncedCount: number;
  failedCount: number;
}

export interface SyncCheckResult {
  synced: Array<{ clientId: string; serverId: string; entity: string }>;
  pendingClientIds: string[];
}

/**
 * RF-01: Separa los clientIds candidatos entre los ya existentes en el servidor y los pendientes.
 */
export function partitionKnownAndPendingClientIds(
  candidateClientIds: string[],
  existingMap: Map<string, { serverId: string; entity: string }>
): SyncCheckResult {
  const synced: Array<{ clientId: string; serverId: string; entity: string }> = [];
  const pendingClientIds: string[] = [];

  for (const rawId of candidateClientIds) {
    const found = existingMap.get(rawId);
    if (found) {
      synced.push({
        clientId: rawId,
        serverId: found.serverId,
        entity: found.entity
      });
    } else {
      pendingClientIds.push(rawId);
    }
  }

  return { synced, pendingClientIds };
}

/**
 * RF-03: Resuelve referencias jerárquicas de zonas y lotes creados offline dentro del mismo lote.
 */
export function resolveParentIds(
  item: {
    zoneId?: string;
    lotId?: string;
    zoneClientId?: string;
    lotClientId?: string;
  },
  clientToServerMap: Map<string, { serverId: string; defaultLotId?: string }>
): { zoneId: string; lotId: string } {
  let resolvedZoneId = item.zoneId;
  let defaultLotIdFromZone: string | undefined;

  if (!resolvedZoneId && item.zoneClientId) {
    const zoneEntry = clientToServerMap.get(item.zoneClientId);
    if (zoneEntry) {
      resolvedZoneId = zoneEntry.serverId;
      defaultLotIdFromZone = zoneEntry.defaultLotId;
    }
  } else if (resolvedZoneId) {
    // Buscar si conocemos el lote por defecto de esa zona
    for (const entry of clientToServerMap.values()) {
      if (entry.serverId === resolvedZoneId && entry.defaultLotId) {
        defaultLotIdFromZone = entry.defaultLotId;
        break;
      }
    }
  }

  if (!resolvedZoneId) {
    throw new BadRequestError(
      'No se pudo resolver la zona o cuartel asociado (zoneId o zoneClientId no encontrado)'
    );
  }

  let resolvedLotId = item.lotId;
  if (!resolvedLotId && item.lotClientId) {
    const lotEntry = clientToServerMap.get(item.lotClientId);
    if (lotEntry) {
      resolvedLotId = lotEntry.serverId;
    }
  }

  if (!resolvedLotId && defaultLotIdFromZone) {
    resolvedLotId = defaultLotIdFromZone;
  }

  if (!resolvedLotId) {
    throw new BadRequestError(
      'No se pudo resolver el lote asociado (lotId o lotClientId no encontrado)'
    );
  }

  return { zoneId: resolvedZoneId, lotId: resolvedLotId };
}

/**
 * RF-07: Calcula de forma pura los contadores del resumen de sincronización por lotes.
 */
export function computeSyncSummary(items: SyncItemResult[]): SyncSummary {
  let createdCount = 0;
  let updatedCount = 0;
  let alreadySyncedCount = 0;
  let failedCount = 0;

  for (const item of items) {
    if (item.status === 'created') createdCount++;
    else if (item.status === 'updated') updatedCount++;
    else if (item.status === 'idempotent_already_synced') alreadySyncedCount++;
    else if (item.status === 'failed') failedCount++;
  }

  return {
    totalReceived: items.length,
    createdCount,
    updatedCount,
    alreadySyncedCount,
    failedCount
  };
}
