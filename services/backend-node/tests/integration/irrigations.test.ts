import { describe, it, expect, beforeEach } from 'vitest';
import request from 'supertest';
import { app } from '../../src/app';
import { resetDatabase } from '../../src/config/prisma';

describe('Integración 002 - Gestión de Turnos e Historial de Riego (Épica 3)', () => {
  let tokenFarmerA: string;
  let tokenFarmerB: string;
  let zoneIdA: string;
  let lotIdA: string;

  beforeEach(async () => {
    await resetDatabase();

    const regA = await request(app).post('/api/v1/auth/register').send({
      email: 'riego.a@parral.cl',
      password: 'password1234',
      name: 'Regador A'
    });
    tokenFarmerA = regA.body.token;

    const regB = await request(app).post('/api/v1/auth/register').send({
      email: 'riego.b@parral.cl',
      password: 'password1234',
      name: 'Regador B'
    });
    tokenFarmerB = regB.body.token;

    const zoneRes = await request(app)
      .post('/api/v1/zones')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        clientId: '30000000-0000-4000-8000-000000000001',
        name: 'Cuartel Norte',
        variety: 'Cabernet',
        sector: 'Sector A'
      });
    zoneIdA = zoneRes.body.zone.id;
    lotIdA = zoneRes.body.zone.lots[0].id;
  });

  it('HU-08 a HU-13: ejecuta el ciclo completo Programado -> Activo -> En pausa -> Activo -> Finalizado con lámina en mm', async () => {
    // 1. Crear turno programado (PB-11)
    const createRes = await request(app)
      .post('/api/v1/irrigations')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        clientId: '31000000-0000-4000-8000-000000000001',
        zoneId: zoneIdA,
        lotId: lotIdA,
        scheduledAt: '2026-11-28T08:00:00.000Z',
        timezoneOffset: '-04:00',
        notes: 'Riego matutino por goteo'
      });

    expect(createRes.status).toBe(201);
    expect(createRes.body.irrigation.status).toBe('SCHEDULED');
    expect(createRes.body.irrigation.statusLabel).toBe('Programado');
    const shiftId = createRes.body.irrigation.id;

    // 2. Iniciar turno (PB-13)
    const startRes = await request(app)
      .patch(`/api/v1/irrigations/${shiftId}/start`)
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({ timestamp: '2026-11-28T08:05:00.000Z' });
    expect(startRes.status).toBe(200);
    expect(startRes.body.irrigation.status).toBe('ACTIVE');
    expect(startRes.body.irrigation.statusLabel).toBe('Activo');

    // 3. Pausar turno (PB-14)
    const pauseRes = await request(app)
      .patch(`/api/v1/irrigations/${shiftId}/pause`)
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({ timestamp: '2026-11-28T09:00:00.000Z' });
    expect(pauseRes.status).toBe(200);
    expect(pauseRes.body.irrigation.status).toBe('PAUSED');
    expect(pauseRes.body.irrigation.statusLabel).toBe('En pausa');

    // 4. Consultar estado actual (PB-18) -> debe aparecer "En pausa"
    const currentRes = await request(app)
      .get('/api/v1/irrigations/current')
      .set('Authorization', `Bearer ${tokenFarmerA}`);
    expect(currentRes.status).toBe(200);
    expect(currentRes.body.irrigations).toHaveLength(1);
    expect(currentRes.body.irrigations[0].statusLabel).toBe('En pausa');

    // 5. Reanudar y Finalizar con lámina en mm (PB-15, PB-16)
    const completeRes = await request(app)
      .patch(`/api/v1/irrigations/${shiftId}/complete`)
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        waterDepthMm: 32.5,
        timestamp: '2026-11-28T11:30:00.000Z'
      });
    expect(completeRes.status).toBe(200);
    expect(completeRes.body.irrigation.status).toBe('COMPLETED');
    expect(completeRes.body.irrigation.statusLabel).toBe('Finalizado');
    expect(completeRes.body.irrigation.waterDepthMm).toBe(32.5);

    // 6. Ya no debe aparecer en current (activos/pendientes)
    const currentAfterRes = await request(app)
      .get('/api/v1/irrigations/current')
      .set('Authorization', `Bearer ${tokenFarmerA}`);
    expect(currentAfterRes.body.irrigations).toHaveLength(0);
  });

  it('RF-11 / RF-12 (PB-19): bloquea modificaciones sobre turnos finalizados (409) y preserva el historial sin sobrescribir', async () => {
    // Turno 1 finalizado
    const s1 = await request(app)
      .post('/api/v1/irrigations')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        clientId: '31000000-0000-4000-8000-000000000010',
        zoneId: zoneIdA,
        lotId: lotIdA,
        status: 'COMPLETED',
        waterDepthMm: 20,
        startedAt: '2026-11-27T08:00:00.000Z',
        completedAt: '2026-11-27T10:00:00.000Z'
      });
    expect(s1.status).toBe(201);
    const shift1Id = s1.body.irrigation.id;

    // Intentar pausar o reiniciar un turno finalizado -> 409 Conflict
    const illegalPause = await request(app)
      .patch(`/api/v1/irrigations/${shift1Id}/pause`)
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({});
    expect(illegalPause.status).toBe(409);

    // Turno 2 en el mismo cuartel y lote
    const s2 = await request(app)
      .post('/api/v1/irrigations')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        clientId: '31000000-0000-4000-8000-000000000011',
        zoneId: zoneIdA,
        lotId: lotIdA,
        status: 'COMPLETED',
        waterDepthMm: 28.4,
        startedAt: '2026-11-28T08:00:00.000Z',
        completedAt: '2026-11-28T10:30:00.000Z'
      });
    expect(s2.status).toBe(201);

    // Historial conserva ambos turnos sin sobrescribir
    const historyRes = await request(app)
      .get(`/api/v1/irrigations/history?zoneId=${zoneIdA}&lotId=${lotIdA}`)
      .set('Authorization', `Bearer ${tokenFarmerA}`);
    expect(historyRes.status).toBe(200);
    expect(historyRes.body.irrigations).toHaveLength(2);
    expect(historyRes.body.irrigations[0].waterDepthMm).toBe(28.4);
    expect(historyRes.body.irrigations[1].waterDepthMm).toBe(20);
  });

  it('RF-03 / RF-04: garantiza idempotencia por clientId y devuelve 404 ante intento de acceso cruzado entre agricultores', async () => {
    const payload = {
      clientId: '31000000-0000-4000-8000-000000000099',
      zoneId: zoneIdA,
      lotId: lotIdA,
      waterDepthMm: 15
    };

    const first = await request(app)
      .post('/api/v1/irrigations')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send(payload);
    expect(first.status).toBe(201);

    const retry = await request(app)
      .post('/api/v1/irrigations')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send(payload);
    expect(retry.status).toBe(200);
    expect(retry.body.idempotent).toBe(true);
    expect(retry.body.irrigation.id).toBe(first.body.irrigation.id);

    // Agricultor B intenta iniciar el turno de A -> 404
    const crossStart = await request(app)
      .patch(`/api/v1/irrigations/${first.body.irrigation.id}/start`)
      .set('Authorization', `Bearer ${tokenFarmerB}`)
      .send({});
    expect(crossStart.status).toBe(404);
  });
});
