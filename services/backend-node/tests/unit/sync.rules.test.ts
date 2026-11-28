import { describe, it, expect } from 'vitest';
import {
  computeSyncSummary,
  partitionKnownAndPendingClientIds,
  resolveParentIds,
  SyncItemResult
} from '../../src/domain/sync.rules';

describe('Dominio Sincronización Offline - Funciones Puras (sync.rules)', () => {
  it('RF-01: clasifica correctamente clientIds ya sincronizados frente a pendientes', () => {
    const knownMap = new Map<string, { serverId: string; entity: string }>([
      [
        '50000000-0000-4000-8000-000000000001',
        { serverId: 'srv-zone-1', entity: 'zone' }
      ],
      [
        '50000000-0000-4000-8000-000000000002',
        { serverId: 'srv-irr-1', entity: 'irrigation' }
      ]
    ]);

    const result = partitionKnownAndPendingClientIds(
      [
        '50000000-0000-4000-8000-000000000001',
        '50000000-0000-4000-8000-000000000099'
      ],
      knownMap
    );

    expect(result.synced).toEqual([
      {
        clientId: '50000000-0000-4000-8000-000000000001',
        serverId: 'srv-zone-1',
        entity: 'zone'
      }
    ]);
    expect(result.pendingClientIds).toEqual(['50000000-0000-4000-8000-000000000099']);
  });

  it('RF-03: resuelve zoneClientId y lotClientId hacia sus serverIds y asigna defaultLotId cuando se omite el lote', () => {
    const map = new Map<string, { serverId: string; defaultLotId?: string }>([
      [
        'client-zone-1',
        { serverId: 'server-zone-1', defaultLotId: 'server-default-lot-1' }
      ],
      ['client-lot-2', { serverId: 'server-lot-2' }]
    ]);

    // Caso 1: referencia por zoneClientId sin lotId explícito -> usa defaultLotId
    const resDefaultLot = resolveParentIds({ zoneClientId: 'client-zone-1' }, map);
    expect(resDefaultLot).toEqual({
      zoneId: 'server-zone-1',
      lotId: 'server-default-lot-1'
    });

    // Caso 2: referencia por zoneClientId y lotClientId explícitos
    const resExplicitLot = resolveParentIds(
      { zoneClientId: 'client-zone-1', lotClientId: 'client-lot-2' },
      map
    );
    expect(resExplicitLot).toEqual({
      zoneId: 'server-zone-1',
      lotId: 'server-lot-2'
    });
  });

  it('RF-07: calcula con precisión los contadores del resumen de sincronización', () => {
    const items: SyncItemResult[] = [
      { clientId: 'c1', serverId: 's1', status: 'created' },
      { clientId: 'c2', serverId: 's2', status: 'created' },
      { clientId: 'c3', serverId: 's3', status: 'updated' },
      { clientId: 'c4', serverId: 's4', status: 'idempotent_already_synced' },
      { clientId: 'c5', serverId: null, status: 'failed', error: 'Dato inválido' }
    ];

    const summary = computeSyncSummary(items);
    expect(summary).toEqual({
      totalReceived: 5,
      createdCount: 2,
      updatedCount: 1,
      alreadySyncedCount: 1,
      failedCount: 1
    });
  });
});
