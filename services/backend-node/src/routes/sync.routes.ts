import { Router } from 'express';
import { SyncController } from '../controllers/sync.controller';
import { authMiddleware } from '../middlewares/auth.middleware';

export const syncRouter = Router();

syncRouter.use(authMiddleware);

syncRouter.post('/check', SyncController.checkPending);
syncRouter.post('/batch', SyncController.syncBatch);
syncRouter.get('/pull', SyncController.pullState);
