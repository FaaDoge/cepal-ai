import express, { Request, Response } from 'express';
import cors from 'cors';
import swaggerUi from 'swagger-ui-express';
import { env } from './config/env';
import { openApiSpec } from './config/swagger';
import { authRouter } from './routes/auth.routes';
import { zoneRouter } from './routes/zone.routes';
import { irrigationRouter } from './routes/irrigation.routes';
import { phytosanitaryRouter } from './routes/phytosanitary.routes';
import { syncRouter } from './routes/sync.routes';
import { errorMiddleware } from './middlewares/error.middleware';

export const app = express();

const rawOrigins = env.CORS_ORIGIN.trim();
const allowedOrigins =
  rawOrigins === '*'
    ? '*'
    : rawOrigins
        .split(',')
        .map((o) => o.trim())
        .filter(Boolean);

app.use(
  cors({
    origin: allowedOrigins,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization']
  })
);
app.use(express.json({ limit: '5mb' }));

const healthHandler = (_req: Request, res: Response): void => {
  res.status(200).json({
    status: 'ok',
    service: 'cepal-backend-node',
    timestamp: new Date().toISOString()
  });
};

app.get('/api/health', healthHandler);
app.get('/api/v1/health', healthHandler);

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

export default app;
