import { describe, it, expect, beforeEach } from 'vitest';
import request from 'supertest';
import { app } from '../../src/app';
import { resetDatabase } from '../../src/config/prisma';

describe('Integración 004 - Sincronización Offline-First por Lotes (Épica 5)', () => {
  let tokenFarmer: string;

  beforeEach(async () => {
    await resetDatabase();

    const reg = await request(app).post('/api/v1/auth/register').send({
      email: 'offline.farmer@parral.cl',
      password: 'password1234',
      name: 'Agricultor Rural Offline'
    });
    tokenFarmer = reg.body.token;
  });

  it('HU-23 / HU-24 / HU-25 / HU-26: sincroniza un lote encadenado creado 100% offline (zona nueva + riego + evaluación fitosanitaria) y es idempotente ante reintentos', async () => {
    const zoneClientId = '60000000-0000-4000-8000-000000000001';
    const irrClientId = '60000000-0000-4000-8000-000000000002';
    const evalClientId = '60000000-0000-4000-8000-000000000003';

    const batchPayload = {
      zones: [
        {
          clientId: zoneClientId,
          name: 'Cuartel Oeste Offline',
          variety: 'Carmenere',
          sector: 'Sector C'
        }
      ],
      irrigations: [
        {
          clientId: irrClientId,
          zoneClientId: zoneClientId,
          status: 'COMPLETED',
          waterDepthMm: 30.0,
          startedAt: '2026-11-28T06:00:00.000Z',
          completedAt: '2026-11-28T08:30:00.000Z'
        }
      ],
      phytosanitary: [
        {
          clientId: evalClientId,
          zoneClientId: zoneClientId,
          diseaseName: 'Oídio',
          confidencePct: 91.2,
          riskLevel: 'Alto',
          evaluatedAt: '2026-11-28T09:00:00.000Z'
        }
      ]
    };

    // 1. Primera sincronización del lote
    const sync1 = await request(app)
      .post('/api/v1/sync/batch')
      .set('Authorization', `Bearer ${tokenFarmer}`)
      .send(batchPayload);

    expect(sync1.status).toBe(200);
    expect(sync1.body.summary).toEqual({
      totalReceived: 3,
      createdCount: 3,
      updatedCount: 0,
      alreadySyncedCount: 0,
      failedCount: 0
    });

    // 2. Reintento por microcorte de red con el mismo lote -> 100% idempotente, 0 duplicados
    const syncRetry = await request(app)
      .post('/api/v1/sync/batch')
      .set('Authorization', `Bearer ${tokenFarmer}`)
      .send(batchPayload);

    expect(syncRetry.status).toBe(200);
    expect(syncRetry.body.summary).toEqual({
      totalReceived: 3,
      createdCount: 0,
      updatedCount: 0,
      alreadySyncedCount: 3,
      failedCount: 0
    });

    // 3. Verificar pendientes con /api/v1/sync/check (HU-22 / PB-29)
    const unknownClientId = '60000000-0000-4000-8000-000000000099';
    const checkRes = await request(app)
      .post('/api/v1/sync/check')
      .set('Authorization', `Bearer ${tokenFarmer}`)
      .send({
        clientIds: [zoneClientId, irrClientId, evalClientId, unknownClientId]
      });

    expect(checkRes.status).toBe(200);
    expect(checkRes.body.synced).toHaveLength(3);
    expect(checkRes.body.pendingClientIds).toEqual([unknownClientId]);
  });

  it('HU-27 / HU-28 (PB-34 / PB-35): aísla fallos por ítem individual guardando los registros válidos del lote sin pérdida de datos', async () => {
    const zoneClientId = '61000000-0000-4000-8000-000000000001';
    const validIrrClientId = '61000000-0000-4000-8000-000000000002';
    const invalidEvalClientId = '61000000-0000-4000-8000-000000000003';

    const mixedBatch = {
      zones: [
        {
          clientId: zoneClientId,
          name: 'Cuartel Resiliente'
        }
      ],
      irrigations: [
        {
          clientId: validIrrClientId,
          zoneClientId: zoneClientId,
          status: 'ACTIVE',
          startedAt: '2026-11-28T07:00:00.000Z'
        }
      ],
      phytosanitary: [
        {
          clientId: invalidEvalClientId,
          zoneClientId: zoneClientId,
          diseaseName: 'Mildiu',
          confidencePct: 199.9, // Inválido (> 100)
          riskLevel: 'Alto'
        }
      ]
    };

    const res = await request(app)
      .post('/api/v1/sync/batch')
      .set('Authorization', `Bearer ${tokenFarmer}`)
      .send(mixedBatch);

    expect(res.status).toBe(200);
    expect(res.body.summary).toEqual({
      totalReceived: 3,
      createdCount: 2,
      updatedCount: 0,
      alreadySyncedCount: 0,
      failedCount: 1
    });
    expect(res.body.results.zones[0].status).toBe('created');
    expect(res.body.results.irrigations[0].status).toBe('created');
    expect(res.body.results.phytosanitary[0].status).toBe('failed');
    expect(res.body.results.phytosanitary[0].error).toMatch(/entre 0 y 100/i);

    // Verificar con pull (HU-29 / PB-36) que los 2 válidos quedaron persistidos
    const pullRes = await request(app)
      .get('/api/v1/sync/pull')
      .set('Authorization', `Bearer ${tokenFarmer}`);

    expect(pullRes.status).toBe(200);
    expect(pullRes.body.zones).toHaveLength(1);
    expect(pullRes.body.irrigations).toHaveLength(1);
    expect(pullRes.body.phytosanitary).toHaveLength(0);
  });
});
