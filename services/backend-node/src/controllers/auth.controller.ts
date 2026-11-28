import { Request, Response, NextFunction } from 'express';
import { loginSchema, registerSchema } from '../schemas/auth.schema';
import { AuthService } from '../services/auth.service';
import { logger } from '../config/logger';

export class AuthController {
  public static async register(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      const validated = registerSchema.parse(req.body);
      const result = await AuthService.register(validated);
      logger.info({ userId: result.user.id }, 'Agricultor registrado exitosamente');
      res.status(201).json(result);
    } catch (error) {
      next(error);
    }
  }

  public static async login(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      const validated = loginSchema.parse(req.body);
      const result = await AuthService.login(validated);
      logger.info({ userId: result.user.id }, 'Inicio de sesión exitoso');
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  public static async logout(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      logger.info({ userId: req.user?.id }, 'Cierre de sesión confirmado');
      res.status(200).json({
        message: 'Sesión finalizada correctamente'
      });
    } catch (error) {
      next(error);
    }
  }
}
