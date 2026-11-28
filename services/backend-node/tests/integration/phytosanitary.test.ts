import { describe, it, expect, beforeEach } from 'vitest';
import request from 'supertest';
import { app } from '../../src/app';
import { resetDatabase } from '../../src/config/prisma';

describe('Integración 003 - Historial de Evaluaciones Fitosanitarias (Épica 4)', () => {
  let tokenFarmerA: string;
  let tokenFarmerB: string;
  let zoneIdA: string;
  let lotIdA: string;

  beforeEach(async () => {
    await resetDatabase();

    const regA = await request(app).post('/api/v1/auth/register').send({
      email: 'fito.a@parral.cl',
      password: 'password1234',
      name: 'Viticultor A'
    });
    tokenFarmerA = regA.body.token;

    const regB = await request(app).post('/api/v1/auth/register').send({
      email: 'fito.b@parral.cl',
      password: 'password1234',
      name: 'Viticultor B'
    });
    tokenFarmerB = regB.body.token;

    const zoneRes = await request(app)
      .post('/api/v1/zones')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        clientId: '40000000-0000-4000-8000-000000000001',
        name: 'Cuartel Sur',
        variety: 'Merlot',
        sector: 'Sector B',
        lots: [{ clientId: '40000000-0000-4000-8000-000000000002', name: 'Lote 2' }]
      });
    zoneIdA = zoneRes.body.zone.id;
    lotIdA = zoneRes.body.zone.lots[0].id;
  });

  it('HU-15 a HU-20: almacena un resultado generado por el diagnosticador IA asociado a cuartel y lote con todos sus atributos', async () => {
    const res = await request(app)
      .post('/api/v1/phytosanitary')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        clientId: '41000000-0000-4000-8000-000000000001',
        zoneId: zoneIdA,
        lotId: lotIdA,
        diseaseName: 'Oídio (Uncinula necator)',
        confidencePct: 94.8,
        riskLevel: 'Alto',
        verdict: 'Presencia activa de micelio blanquecino en envés foliar. Aplicar azufre.',
        evaluatedAt: '2026-11-28T09:15:00.000Z',
        timezoneOffset: '-04:00'
      });

    expect(res.status).toBe(201);
    expect(res.body.evaluation).toEqual(
      expect.objectContaining({
        diseaseName: 'Oídio (Uncinula necator)',
        confidencePct: 94.8,
        riskLevel: 'HIGH',
        riskLevelLabel: 'Alto',
        zoneName: 'Cuartel Sur',
        lotName: 'Lote 2'
      })
    );
  });

  it('RF-02 / RF-07 / RF-08 (HU-21): garantiza idempotencia por clientId y preserva múltiples evaluaciones históricas en el mismo lote sin sobrescribir', async () => {
    const eval1Payload = {
      clientId: '41000000-0000-4000-8000-000000000010',
      zoneId: zoneIdA,
      lotId: lotIdA,
      diseaseName: 'Mildiu',
      confidencePct: 88.2,
      riskLevel: 'Medio',
      evaluatedAt: '2026-11-27T14:00:00.000Z'
    };

    const first = await request(app)
      .post('/api/v1/phytosanitary')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send(eval1Payload);
    expect(first.status).toBe(201);

    // Reintento con el mismo clientId -> 200 idempotente
    const retry = await request(app)
      .post('/api/v1/phytosanitary')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send(eval1Payload);
    expect(retry.status).toBe(200);
    expect(retry.body.idempotent).toBe(true);
    expect(retry.body.evaluation.id).toBe(first.body.evaluation.id);

    // Segunda evaluación distinta en el mismo lote
    const second = await request(app)
      .post('/api/v1/phytosanitary')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        clientId: '41000000-0000-4000-8000-000000000011',
        zoneId: zoneIdA,
        lotId: lotIdA,
        diseaseName: 'Hoja sana',
        confidencePct: 99.1,
        riskLevel: 'Bajo',
        evaluatedAt: '2026-11-28T10:00:00.000Z'
      });
    expect(second.status).toBe(201);

    // Consulta de historial completo
    const listRes = await request(app)
      .get(`/api/v1/phytosanitary?zoneId=${zoneIdA}&lotId=${lotIdA}`)
      .set('Authorization', `Bearer ${tokenFarmerA}`);
    expect(listRes.status).toBe(200);
    expect(listRes.body.evaluations).toHaveLength(2);
    expect(listRes.body.evaluations[0].diseaseName).toBe('Hoja sana');
    expect(listRes.body.evaluations[1].diseaseName).toBe('Mildiu');

    // Filtrado por nivel de riesgo
    const riskFilterRes = await request(app)
      .get('/api/v1/phytosanitary?riskLevel=Medio')
      .set('Authorization', `Bearer ${tokenFarmerA}`);
    expect(riskFilterRes.status).toBe(200);
    expect(riskFilterRes.body.evaluations).toHaveLength(1);
    expect(riskFilterRes.body.evaluations[0].diseaseName).toBe('Mildiu');
  });

  it('RF-03 / RF-04 / RF-05 / RF-10: rechaza confianza fuera de [0,100] (400) y devuelve 404 ante acceso de otro agricultor', async () => {
    const badConfidence = await request(app)
      .post('/api/v1/phytosanitary')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        clientId: '41000000-0000-4000-8000-000000000020',
        zoneId: zoneIdA,
        lotId: lotIdA,
        diseaseName: 'Botrytis',
        confidencePct: 145,
        riskLevel: 'Alto'
      });
    expect(badConfidence.status).toBe(400);

    const validEval = await request(app)
      .post('/api/v1/phytosanitary')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        clientId: '41000000-0000-4000-8000-000000000021',
        zoneId: zoneIdA,
        lotId: lotIdA,
        diseaseName: 'Botrytis',
        confidencePct: 91,
        riskLevel: 'Crítico'
      });
    const evalId = validEval.body.evaluation.id;

    // Agricultor B intenta ver el dictamen de A -> 404
    const crossDetail = await request(app)
      .get(`/api/v1/phytosanitary/${evalId}`)
      .set('Authorization', `Bearer ${tokenFarmerB}`);
    expect(crossDetail.status).toBe(404);
  });
});
