import { Router } from 'express';
import { IrrigationController } from '../controllers/irrigation.controller';
import { authMiddleware } from '../middlewares/auth.middleware';

export const irrigationRouter = Router();

irrigationRouter.use(authMiddleware);

irrigationRouter.post('/', IrrigationController.createShift);
irrigationRouter.get('/current', IrrigationController.getCurrentShifts);
irrigationRouter.get('/history', IrrigationController.getHistoryShifts);
irrigationRouter.patch('/:id/start', IrrigationController.startShift);
irrigationRouter.patch('/:id/pause', IrrigationController.pauseShift);
irrigationRouter.patch('/:id/complete', IrrigationController.completeShift);
