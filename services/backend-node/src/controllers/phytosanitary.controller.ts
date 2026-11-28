import { Request, Response, NextFunction } from 'express';
import {
  createEvaluationSchema,
  queryEvaluationsSchema
} from '../schemas/phytosanitary.schema';
import { uuidParamSchema } from '../schemas/zone.schema';
import {
  aiAnalyzeRequestSchema,
  aiChatRequestSchema,
  AiIntegrationService
} from '../services/ai_integration.service';
import { PhytosanitaryService } from '../services/phytosanitary.service';
import { UnauthorizedError } from '../utils/errors';

export class PhytosanitaryController {
  public static async createEvaluation(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const validated = createEvaluationSchema.parse(req.body);
      const { evaluation, isIdempotentHit } =
        await PhytosanitaryService.recordEvaluationIdempotent(req.user.id, validated);
      res.status(isIdempotentHit ? 200 : 201).json({
        evaluation,
        idempotent: isIdempotentHit
      });
    } catch (error) {
      next(error);
    }
  }

  public static async analyzeWithAiEngine(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const validated = aiAnalyzeRequestSchema.parse(req.body);
      const result = await AiIntegrationService.analyzeAndPersist(
        req.user.id,
        validated
      );
      res.status(result.idempotent ? 200 : 201).json(result);
    } catch (error) {
      next(error);
    }
  }

  public static async chatWithAiEngine(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const validated = aiChatRequestSchema.parse(req.body);
      const result = await AiIntegrationService.askBrixyChat(validated);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  public static async listEvaluations(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const filters = queryEvaluationsSchema.parse(req.query);
      const evaluations = await PhytosanitaryService.listEvaluationsForFarmer(
        req.user.id,
        filters
      );
      res.status(200).json({ evaluations });
    } catch (error) {
      next(error);
    }
  }

  public static async getEvaluationById(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const { id } = uuidParamSchema.parse(req.params);
      const evaluation = await PhytosanitaryService.getEvaluationByIdForFarmer(
        req.user.id,
        id
      );
      res.status(200).json({ evaluation });
    } catch (error) {
      next(error);
    }
  }
}
