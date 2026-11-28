import { z } from 'zod';

export const createIrrigationSchema = z.object({
  clientId: z
    .string({ required_error: 'El clientId del turno de riego es obligatorio' })
    .uuid('El clientId del turno de riego debe ser un UUID válido'),
  zoneId: z
    .string({ required_error: 'El identificador de la zona/cuartel es obligatorio' })
    .uuid('El zoneId debe ser un UUID válido'),
  lotId: z
    .string({ required_error: 'El identificador del lote es obligatorio' })
    .uuid('El lotId debe ser un UUID válido'),
  status: z.string().optional(),
  waterDepthMm: z
    .number({ invalid_type_error: 'La lámina en mm debe ser un número' })
    .positive('La lámina de riego en milímetros (mm) debe ser mayor a 0')
    .optional(),
  scheduledAt: z.string().datetime({ offset: true }).optional(),
  startedAt: z.string().datetime({ offset: true }).optional(),
  pausedAt: z.string().datetime({ offset: true }).optional(),
  completedAt: z.string().datetime({ offset: true }).optional(),
  timezoneOffset: z.string().default('-04:00'),
  notes: z.string().max(500).optional()
});

export const transitionTimestampSchema = z.object({
  timestamp: z.string().datetime({ offset: true }).optional(),
  notes: z.string().max(500).optional()
});

export const completeIrrigationSchema = z.object({
  waterDepthMm: z
    .number({ invalid_type_error: 'La lámina en mm debe ser un número' })
    .positive('La lámina de riego en milímetros (mm) debe ser mayor a 0')
    .optional(),
  timestamp: z.string().datetime({ offset: true }).optional(),
  notes: z.string().max(500).optional()
});

export const queryIrrigationSchema = z.object({
  zoneId: z.string().uuid('El filtro zoneId debe ser un UUID válido').optional(),
  lotId: z.string().uuid('El filtro lotId debe ser un UUID válido').optional(),
  status: z.string().optional(),
  from: z.string().datetime({ offset: true }).optional(),
  to: z.string().datetime({ offset: true }).optional()
});

export type CreateIrrigationInput = z.infer<typeof createIrrigationSchema>;
export type TransitionTimestampInput = z.infer<typeof transitionTimestampSchema>;
export type CompleteIrrigationInput = z.infer<typeof completeIrrigationSchema>;
export type QueryIrrigationInput = z.infer<typeof queryIrrigationSchema>;
