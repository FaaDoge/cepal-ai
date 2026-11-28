import { z } from 'zod';

export const createEvaluationSchema = z.object({
  clientId: z
    .string({ required_error: 'El clientId de la evaluación es obligatorio' })
    .uuid('El clientId de la evaluación debe ser un UUID válido'),
  zoneId: z
    .string({ required_error: 'El identificador de la zona/cuartel es obligatorio' })
    .uuid('El zoneId debe ser un UUID válido'),
  lotId: z
    .string({ required_error: 'El identificador del lote es obligatorio' })
    .uuid('El lotId debe ser un UUID válido'),
  diseaseName: z
    .string({ required_error: 'El nombre de la enfermedad o condición es obligatorio' })
    .trim()
    .min(1, 'El nombre de la enfermedad o condición no puede estar vacío')
    .max(150, 'El nombre de la enfermedad no puede superar 150 caracteres'),
  confidencePct: z
    .number({
      required_error: 'El porcentaje de confianza es obligatorio',
      invalid_type_error: 'El porcentaje de confianza debe ser un número'
    })
    .min(0, 'El porcentaje de confianza debe estar entre 0 y 100')
    .max(100, 'El porcentaje de confianza debe estar entre 0 y 100'),
  riskLevel: z
    .string({ required_error: 'El nivel de riesgo es obligatorio' })
    .trim()
    .min(1, 'El nivel de riesgo es obligatorio'),
  verdict: z.string().trim().max(1000).optional(),
  imageRef: z.string().trim().max(500).optional(),
  evaluatedAt: z.string().datetime({ offset: true }).optional(),
  timezoneOffset: z.string().default('-04:00')
});

export const queryEvaluationsSchema = z.object({
  zoneId: z.string().uuid('El filtro zoneId debe ser un UUID válido').optional(),
  lotId: z.string().uuid('El filtro lotId debe ser un UUID válido').optional(),
  riskLevel: z.string().optional(),
  from: z.string().datetime({ offset: true }).optional(),
  to: z.string().datetime({ offset: true }).optional()
});

export type CreateEvaluationInput = z.infer<typeof createEvaluationSchema>;
export type QueryEvaluationsInput = z.infer<typeof queryEvaluationsSchema>;
