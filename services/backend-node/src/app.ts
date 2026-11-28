import express from 'express';
import cors from 'cors';
import swaggerUi from 'swagger-ui-express';
import { openApiSpec } from './config/swagger';
import { authRouter } from './routes/auth.routes';
import { zoneRouter } from './routes/zone.routes';
import { irrigationRouter } from './routes/irrigation.routes';
import { phytosanitaryRouter } from './routes/phytosanitary.routes';
import { syncRouter } from './routes/sync.routes';
import { errorMiddleware } from './middlewares/error.middleware';

export const app = express();

app.use(cors());
app.use(express.json({ limit: '5mb' }));

app.get('/api/v1/health', (_req, res) => {
  res.status(200).json({
    status: 'ok',
    service: 'cepal-backend-node',
    timestamp: new Date().toISOString()
  });
});

app.use('/api/docs', swaggerUi.serve, swaggerUi.setup(openApiSpec));
app.get('/api/docs.json', (_req, res) => {
  res.status(200).json(openApiSpec);
});

app.use('/api/v1/auth', authRouter);
app.use('/api/v1/zones', zoneRouter);
app.use('/api/v1/irrigations', irrigationRouter);
app.use('/api/v1/phytosanitary', phytosanitaryRouter);
app.use('/api/v1/sync', syncRouter);

app.use(errorMiddleware);
