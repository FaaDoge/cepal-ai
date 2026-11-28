import { Router } from 'express';
import { PhytosanitaryController } from '../controllers/phytosanitary.controller';
import { authMiddleware } from '../middlewares/auth.middleware';

export const phytosanitaryRouter = Router();

phytosanitaryRouter.use(authMiddleware);

phytosanitaryRouter.post('/', PhytosanitaryController.createEvaluation);
phytosanitaryRouter.post('/analyze', PhytosanitaryController.analyzeWithAiEngine);
phytosanitaryRouter.post('/chat', PhytosanitaryController.chatWithAiEngine);
phytosanitaryRouter.get('/', PhytosanitaryController.listEvaluations);
phytosanitaryRouter.get('/:id', PhytosanitaryController.getEvaluationById);
