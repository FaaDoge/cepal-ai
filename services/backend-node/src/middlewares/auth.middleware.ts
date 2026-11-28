import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import { env } from '../config/env';
import { UnauthorizedError } from '../utils/errors';
import { JwtClaimPayload } from '../domain/auth.rules';

export interface AuthenticatedUser {
  id: string;
  email: string;
}

declare global {
  namespace Express {
    interface Request {
      user?: AuthenticatedUser;
    }
  }
}

export function authMiddleware(req: Request, _res: Response, next: NextFunction): void {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return next(
      new UnauthorizedError('No autorizado: token de sesión ausente o formato inválido')
    );
  }

  const token = authHeader.slice(7).trim();
  if (!token) {
    return next(new UnauthorizedError('No autorizado: token de sesión vacío'));
  }

  try {
    const decoded = jwt.verify(token, env.JWT_SECRET) as JwtClaimPayload;
    req.user = {
      id: decoded.sub,
      email: decoded.email
    };
    return next();
  } catch {
    return next(
      new UnauthorizedError('No autorizado: el token de sesión es inválido o ha expirado')
    );
  }
}
