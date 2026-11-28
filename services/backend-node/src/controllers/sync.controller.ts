import { Request, Response, NextFunction } from 'express';
import {
  syncBatchSchema,
  syncCheckSchema,
  syncPullQuerySchema
} from '../schemas/sync.schema';
import { SyncService } from '../services/sync.service';
import { UnauthorizedError } from '../utils/errors';

export class SyncController {
  public static async checkPending(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const validated = syncCheckSchema.parse(req.body);
      const result = await SyncService.checkPendingClientIds(
        req.user.id,
        validated
      );
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  public static async syncBatch(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const validated = syncBatchSchema.parse(req.body ?? {});
      const result = await SyncService.processBatchSync(req.user.id, validated);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  public static async pullState(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const query = syncPullQuerySchema.parse(req.query);
      const result = await SyncService.pullConsolidatedState(req.user.id, query);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }
}
