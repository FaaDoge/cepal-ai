import dotenv from 'dotenv';
import { z } from 'zod';

dotenv.config();

const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().positive().default(3001),
  DATABASE_URL: z
    .string()
    .default('postgresql://postgres:postgres@localhost:5432/cepal_mvp?schema=public'),
  JWT_SECRET: z
    .string()
    .min(16)
    .default('cepal_mvp_rural_secret_key_change_in_production_2026'),
  JWT_EXPIRES_IN: z.string().default('14d'),
  CORS_ORIGIN: z.string().default('*'),
  AI_ENGINE_BASE_URL: z
    .string()
    .default('https://cepal-ai-engine-643488404993.us-central1.run.app'),
  AI_ENGINE_HEALTH_URL: z
    .string()
    .default('https://cepal-ai-engine-643488404993.us-central1.run.app/health'),
  AI_ENGINE_ANALYZE_URL: z
    .string()
    .default('https://cepal-ai-engine-643488404993.us-central1.run.app/api/v1/analyze'),
  AI_ENGINE_CHAT_URL: z
    .string()
    .default('https://cepal-ai-engine-643488404993.us-central1.run.app/api/v1/chat'),
  LOG_LEVEL: z.enum(['fatal', 'error', 'warn', 'info', 'debug', 'trace', 'silent']).default('info')
});

export const env = envSchema.parse(process.env);
