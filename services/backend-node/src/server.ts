import { app } from './app';
import { env } from './config/env';
import { logger } from './config/logger';

if (process.env.VERCEL !== '1' && env.NODE_ENV !== 'test') {
  app.listen(env.PORT, () => {
    logger.info(
      { port: env.PORT, env: env.NODE_ENV },
      `Servidor CEPAL Backend ejecutándose en http://localhost:${env.PORT}`
    );
  });
}

export default app;
