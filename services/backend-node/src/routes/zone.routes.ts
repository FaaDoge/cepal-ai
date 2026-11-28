import { Router } from 'express';
import { ZoneController } from '../controllers/zone.controller';
import { authMiddleware } from '../middlewares/auth.middleware';

export const zoneRouter = Router();

zoneRouter.use(authMiddleware);

zoneRouter.post('/', ZoneController.createZone);
zoneRouter.get('/', ZoneController.listZones);
zoneRouter.get('/:id', ZoneController.getZoneById);
zoneRouter.post('/:id/lots', ZoneController.createLot);
