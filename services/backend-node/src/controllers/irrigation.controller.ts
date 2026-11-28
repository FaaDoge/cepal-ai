import { Request, Response, NextFunction } from 'express';
import {
  completeIrrigationSchema,
  createIrrigationSchema,
  queryIrrigationSchema,
  transitionTimestampSchema
} from '../schemas/irrigation.schema';
import { uuidParamSchema } from '../schemas/zone.schema';
import { IrrigationService } from '../services/irrigation.service';
import { UnauthorizedError } from '../utils/errors';

export class IrrigationController {
  public static async createShift(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const validated = createIrrigationSchema.parse(req.body);
      const { irrigation, isIdempotentHit } =
        await IrrigationService.createShiftIdempotent(req.user.id, validated);
      res.status(isIdempotentHit ? 200 : 201).json({
        irrigation,
        idempotent: isIdempotentHit
      });
    } catch (error) {
      next(error);
    }
  }

  public static async startShift(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const { id } = uuidParamSchema.parse(req.params);
      const validated = transitionTimestampSchema.parse(req.body ?? {});
      const irrigation = await IrrigationService.startShift(req.user.id, id, validated);
      res.status(200).json({ irrigation });
    } catch (error) {
      next(error);
    }
  }

  public static async pauseShift(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const { id } = uuidParamSchema.parse(req.params);
      const validated = transitionTimestampSchema.parse(req.body ?? {});
      const irrigation = await IrrigationService.pauseShift(req.user.id, id, validated);
      res.status(200).json({ irrigation });
    } catch (error) {
      next(error);
    }
  }

  public static async completeShift(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const { id } = uuidParamSchema.parse(req.params);
      const validated = completeIrrigationSchema.parse(req.body ?? {});
      const irrigation = await IrrigationService.completeShift(
        req.user.id,
        id,
        validated
      );
      res.status(200).json({ irrigation });
    } catch (error) {
      next(error);
    }
  }

  public static async getCurrentShifts(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const filters = queryIrrigationSchema.parse(req.query);
      const irrigations = await IrrigationService.listCurrentShifts(
        req.user.id,
        filters
      );
      res.status(200).json({ irrigations });
    } catch (error) {
      next(error);
    }
  }

  public static async getHistoryShifts(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const filters = queryIrrigationSchema.parse(req.query);
      const irrigations = await IrrigationService.listHistoryShifts(
        req.user.id,
        filters
      );
      res.status(200).json({ irrigations });
    } catch (error) {
      next(error);
    }
  }
}
