import { describe, it, expect, beforeEach } from 'vitest';
import request from 'supertest';
import { app } from '../../src/app';
import { resetDatabase } from '../../src/config/prisma';

describe('Integración 001 - Autenticación y Seguridad (Épica 1)', () => {
  beforeEach(async () => {
    await resetDatabase();
  });

  it('GET /api/health y GET /api/v1/health responden estado 200 OK y GET /api/docs.json expone OpenAPI', async () => {
    const resV1 = await request(app).get('/api/v1/health');
    expect(resV1.status).toBe(200);
    expect(resV1.body.status).toBe('ok');

    const resAlias = await request(app).get('/api/health');
    expect(resAlias.status).toBe(200);
    expect(resAlias.body.status).toBe('ok');

    const docsRes = await request(app).get('/api/docs.json');
    expect(docsRes.status).toBe(200);
    expect(docsRes.body.openapi).toBe('3.0.3');
  });

  it('RF-01: registra un agricultor nuevo, normaliza su email y retorna token de sesión inmediatamente (auto-login)', async () => {
    const res = await request(app)
      .post('/api/v1/auth/register')
      .send({
        email: '  Pedro.Vinedo@Campo.CL ',
        password: 'passwordSeguro123',
        name: 'Pedro Agricultor'
      });

    expect(res.status).toBe(201);
    expect(res.body.token).toBeDefined();
    expect(typeof res.body.token).toBe('string');
    expect(res.body.user).toEqual(
      expect.objectContaining({
        email: 'pedro.vinedo@campo.cl',
        name: 'Pedro Agricultor'
      })
    );
    expect(res.body.user.passwordHash).toBeUndefined();
    expect(res.body.user.password).toBeUndefined();
  });

  it('RF-02: rechaza con 409 el registro de un correo electrónico ya existente con mensaje en español', async () => {
    await request(app).post('/api/v1/auth/register').send({
      email: 'duplicado@campo.cl',
      password: 'password123'
    });

    const res = await request(app).post('/api/v1/auth/register').send({
      email: 'DUPLICADO@campo.cl',
      password: 'otroPassword123'
    });

    expect(res.status).toBe(409);
    expect(res.body.error).toMatch(/correo electrónico ya se encuentra registrado/i);
  });

  it('RF-03: rechaza con 400 contraseñas menores a 8 caracteres o correos inválidos en español', async () => {
    const res = await request(app).post('/api/v1/auth/register').send({
      email: 'correo-invalido',
      password: '12345'
    });

    expect(res.status).toBe(400);
    expect(res.body.error).toBeDefined();
  });

  it('RF-04 / RF-05: permite iniciar sesión con credenciales válidas (200) y rechaza inválidas (401)', async () => {
    await request(app).post('/api/v1/auth/register').send({
      email: 'login@campo.cl',
      password: 'miPasswordRural88',
      name: 'Ana Viticultora'
    });

    const okRes = await request(app).post('/api/v1/auth/login').send({
      email: 'LOGIN@campo.cl',
      password: 'miPasswordRural88'
    });
    expect(okRes.status).toBe(200);
    expect(okRes.body.token).toBeDefined();
    expect(okRes.body.user.email).toBe('login@campo.cl');

    const badPass = await request(app).post('/api/v1/auth/login').send({
      email: 'login@campo.cl',
      password: 'passwordIncorrecto'
    });
    expect(badPass.status).toBe(401);
    expect(badPass.body.error).toMatch(/credenciales inválidas/i);

    const unknownUser = await request(app).post('/api/v1/auth/login').send({
      email: 'noexiste@campo.cl',
      password: 'miPasswordRural88'
    });
    expect(unknownUser.status).toBe(401);
  });

  it('RF-06 / RF-07 / RF-08: protege logout y endpoints privados exigiendo token JWT válido', async () => {
    const noTokenRes = await request(app).post('/api/v1/auth/logout');
    expect(noTokenRes.status).toBe(401);

    const reg = await request(app).post('/api/v1/auth/register').send({
      email: 'sesion@campo.cl',
      password: 'passwordValido123'
    });

    const logoutRes = await request(app)
      .post('/api/v1/auth/logout')
      .set('Authorization', `Bearer ${reg.body.token}`);

    expect(logoutRes.status).toBe(200);
    expect(logoutRes.body.message).toMatch(/sesión finalizada/i);
  });
});
