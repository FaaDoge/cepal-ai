export interface JwtClaimPayload {
  sub: string;
  email: string;
}

/**
 * RF-01: Normaliza un correo electrónico eliminando espacios laterales y convirtiendo a minúsculas.
 */
export function normalizeEmail(rawEmail: string): string {
  return rawEmail.trim().toLowerCase();
}

/**
 * RF-03: Verifica que la contraseña cumpla con la longitud mínima de 8 caracteres.
 */
export function isValidPasswordLength(password: string): boolean {
  return typeof password === 'string' && password.length >= 8;
}

/**
 * RF-04: Construye los claims mínimos seguros para el token JWT sin exponer hashes ni secretos.
 */
export function buildJwtPayload(user: { id: string; email: string }): JwtClaimPayload {
  return {
    sub: user.id,
    email: user.email
  };
}
