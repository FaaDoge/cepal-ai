import { z } from 'zod';

export const lotDraftSchema = z.object({
  clientId: z
    .string({ required_error: 'El clientId del lote es obligatorio' })
    .uuid('El clientId del lote debe ser un UUID válido'),
  name: z
    .string({ required_error: 'El nombre del lote es obligatorio' })
    .trim()
    .min(1, 'El nombre del lote no puede estar vacío')
    .max(100, 'El nombre del lote no puede superar 100 caracteres')
});

export const createZoneSchema = z.object({
  clientId: z
    .string({ required_error: 'El clientId de la zona es obligatorio' })
    .uuid('El clientId de la zona debe ser un UUID válido'),
  name: z
    .string({ required_error: 'El nombre de la zona o cuartel es obligatorio' })
    .trim()
    .min(1, 'El nombre de la zona o cuartel no puede estar vacío')
    .max(120, 'El nombre de la zona no puede superar 120 caracteres'),
  variety: z.string().trim().max(100).optional(),
  sector: z.string().trim().max(100).optional(),
  surfaceHa: z
    .number({ invalid_type_error: 'La superficie debe ser un número' })
    .positive('La superficie en hectáreas debe ser mayor a 0')
    .optional(),
  lots: z.array(lotDraftSchema).optional()
});

export const createLotSchema = lotDraftSchema;

export const uuidParamSchema = z.object({
  id: z.string().uuid('El identificador proporcionado debe ser un UUID válido')
});

export type CreateZoneInput = z.infer<typeof createZoneSchema>;
export type CreateLotInput = z.infer<typeof createLotSchema>;
