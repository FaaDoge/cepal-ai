import { describe, it, expect, beforeEach } from 'vitest';
import request from 'supertest';
import { app } from '../../src/app';
import { resetDatabase } from '../../src/config/prisma';

describe('Integración 001 - Gestión de Zonas, Cuarteles y Lotes (Épica 2 + PB-05)', () => {
  let tokenFarmerA: string;
  let tokenFarmerB: string;

  beforeEach(async () => {
    await resetDatabase();

    const regA = await request(app).post('/api/v1/auth/register').send({
      email: 'agricultor.a@parral.cl',
      password: 'password1234',
      name: 'Agricultor A'
    });
    tokenFarmerA = regA.body.token;

    const regB = await request(app).post('/api/v1/auth/register').send({
      email: 'agricultor.b@parral.cl',
      password: 'password1234',
      name: 'Agricultor B'
    });
    tokenFarmerB = regB.body.token;
  });

  it('RF-10 / RF-11 / RF-16: crea una zona/cuartel sin lotes explícitos y genera automáticamente "Lote 1"', async () => {
    const res = await request(app)
      .post('/api/v1/zones')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        clientId: '10000000-0000-4000-8000-000000000001',
        name: 'Cuartel Norte',
        variety: 'Cabernet Sauvignon',
        sector: 'Sector A',
        surfaceHa: 4.5
      });

    expect(res.status).toBe(201);
    expect(res.body.zone.name).toBe('Cuartel Norte');
    expect(res.body.zone.variety).toBe('Cabernet Sauvignon');
    expect(res.body.zone.lots).toHaveLength(1);
    expect(res.body.zone.lots[0].name).toBe('Lote 1');
    expect(res.body.zone.lots[0].id).toBeDefined();
  });

  it('RF-12: garantiza idempotencia cuando el cliente reenvía el mismo clientId de zona (200 OK sin duplicar)', async () => {
    const payload = {
      clientId: '10000000-0000-4000-8000-000000000002',
      name: 'Cuartel Sur',
      variety: 'Merlot',
      sector: 'Sector B'
    };

    const first = await request(app)
      .post('/api/v1/zones')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send(payload);
    expect(first.status).toBe(201);

    const retry = await request(app)
      .post('/api/v1/zones')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send(payload);
    expect(retry.status).toBe(200);
    expect(retry.body.idempotent).toBe(true);
    expect(retry.body.zone.id).toBe(first.body.zone.id);

    const list = await request(app)
      .get('/api/v1/zones')
      .set('Authorization', `Bearer ${tokenFarmerA}`);
    expect(list.body.zones).toHaveLength(1);
  });

  it('RF-13: rechaza nombres de zona duplicados para el mismo agricultor (409), pero permite que otro agricultor use el mismo nombre', async () => {
    await request(app)
      .post('/api/v1/zones')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        clientId: '10000000-0000-4000-8000-000000000003',
        name: 'Cuartel Este'
      });

    const duplicateSameFarmer = await request(app)
      .post('/api/v1/zones')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        clientId: '10000000-0000-4000-8000-000000000004',
        name: '  cuartel   este '
      });
    expect(duplicateSameFarmer.status).toBe(409);

    const otherFarmerSameName = await request(app)
      .post('/api/v1/zones')
      .set('Authorization', `Bearer ${tokenFarmerB}`)
      .send({
        clientId: '20000000-0000-4000-8000-000000000001',
        name: 'Cuartel Este'
      });
    expect(otherFarmerSameName.status).toBe(201);
  });

  it('RF-09 / RF-14 / RF-15 (PB-05): aísla datos por agricultor y responde 404 ante intento de consultar o agregar lotes a zona ajena', async () => {
    const createdByA = await request(app)
      .post('/api/v1/zones')
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        clientId: '10000000-0000-4000-8000-000000000005',
        name: 'Cuartel Privado A'
      });
    const zoneIdA = createdByA.body.zone.id;

    // Agricultor B lista sus zonas -> vacío
    const listB = await request(app)
      .get('/api/v1/zones')
      .set('Authorization', `Bearer ${tokenFarmerB}`);
    expect(listB.status).toBe(200);
    expect(listB.body.zones).toHaveLength(0);

    // Agricultor B intenta ver detalle de zona de A -> 404
    const detailB = await request(app)
      .get(`/api/v1/zones/${zoneIdA}`)
      .set('Authorization', `Bearer ${tokenFarmerB}`);
    expect(detailB.status).toBe(404);

    // Agricultor B intenta añadir un lote a la zona de A -> 404
    const addLotB = await request(app)
      .post(`/api/v1/zones/${zoneIdA}/lots`)
      .set('Authorization', `Bearer ${tokenFarmerB}`)
      .send({
        clientId: '20000000-0000-4000-8000-000000000009',
        name: 'Lote Intruso'
      });
    expect(addLotB.status).toBe(404);

    // Agricultor A sí puede añadir "Lote 2" a su propia zona (y de forma idempotente)
    const addLotA = await request(app)
      .post(`/api/v1/zones/${zoneIdA}/lots`)
      .set('Authorization', `Bearer ${tokenFarmerA}`)
      .send({
        clientId: '10000000-0000-4000-8000-000000000099',
        name: 'Lote 2'
      });
    expect(addLotA.status).toBe(201);
    expect(addLotA.body.lot.name).toBe('Lote 2');
  });
});
