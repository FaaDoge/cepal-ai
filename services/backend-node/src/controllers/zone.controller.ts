import { Request, Response, NextFunction } from 'express';
import {
  createLotSchema,
  createZoneSchema,
  uuidParamSchema
} from '../schemas/zone.schema';
import { ZoneService } from '../services/zone.service';
import { UnauthorizedError } from '../utils/errors';

export class ZoneController {
  public static async createZone(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const validated = createZoneSchema.parse(req.body);
      const { zone, isIdempotentHit } = await ZoneService.createZoneIdempotent(
        req.user.id,
        validated
      );
      res.status(isIdempotentHit ? 200 : 201).json({
        zone,
        idempotent: isIdempotentHit
      });
    } catch (error) {
      next(error);
    }
  }

  public static async listZones(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const zones = await ZoneService.listZonesByFarmer(req.user.id);
      res.status(200).json({ zones });
    } catch (error) {
      next(error);
    }
  }

  public static async getZoneById(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const { id } = uuidParamSchema.parse(req.params);
      const zone = await ZoneService.getZoneByIdForFarmer(req.user.id, id);
      res.status(200).json({ zone });
    } catch (error) {
      next(error);
    }
  }

  public static async createLot(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const { id: zoneId } = uuidParamSchema.parse(req.params);
      const validated = createLotSchema.parse(req.body);
      const { lot, isIdempotentHit } = await ZoneService.createLotIdempotent(
        req.user.id,
        zoneId,
        validated
      );
      res.status(isIdempotentHit ? 200 : 201).json({
        lot,
        idempotent: isIdempotentHit
      });
    } catch (error) {
      next(error);
    }
  }
}
