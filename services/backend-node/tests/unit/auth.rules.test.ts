import { describe, it, expect } from 'vitest';
import { normalizeEmail, isValidPasswordLength, buildJwtPayload } from '../../src/domain/auth.rules';

describe('Dominio Auth - Funciones Puras (auth.rules)', () => {
  it('RF-01: normaliza correos electrónicos a minúsculas y elimina espacios laterales', () => {
    expect(normalizeEmail('  Agricultor.Norte@Parral.CL  ')).toBe('agricultor.norte@parral.cl');
    expect(normalizeEmail('VITICULTOR@CEPAL.ORG')).toBe('viticultor@cepal.org');
  });

  it('RF-03: valida que la contraseña tenga al menos 8 caracteres', () => {
    expect(isValidPasswordLength('1234567')).toBe(false);
    expect(isValidPasswordLength('')).toBe(false);
    expect(isValidPasswordLength('12345678')).toBe(true);
    expect(isValidPasswordLength('ParralSeguro2026')).toBe(true);
  });

  it('RF-04: construye claims de sesión JWT sin exponer datos sensibles', () => {
    const payload = buildJwtPayload({
      id: '550e8400-e29b-41d4-a716-446655440000',
      email: 'juan@viña.cl'
    });
    expect(payload).toEqual({
      sub: '550e8400-e29b-41d4-a716-446655440000',
      email: 'juan@viña.cl'
    });
    expect((payload as Record<string, unknown>).passwordHash).toBeUndefined();
  });
});
