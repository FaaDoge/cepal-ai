import { z } from 'zod';

export const syncCheckSchema = z.object({
  clientIds: z
    .array(z.string().uuid('Cada clientId a verificar debe ser un UUID válido'))
    .max(500, 'No se pueden verificar más de 500 clientIds por petición')
});

/**
 * El contenedor del batch valida que sean arreglos y delega la validación fina de cada ítem
 * al bucle del servicio para garantizar éxito parcial seguro (RF-06 / PB-34).
 */
export const syncBatchSchema = z.object({
  zones: z.array(z.record(z.unknown())).max(200).optional().default([]),
  lots: z.array(z.record(z.unknown())).max(200).optional().default([]),
  irrigations: z.array(z.record(z.unknown())).max(200).optional().default([]),
  phytosanitary: z.array(z.record(z.unknown())).max(200).optional().default([])
});

export const syncPullQuerySchema = z.object({
  since: z.string().datetime({ offset: true }).optional()
});

export type SyncCheckInput = z.infer<typeof syncCheckSchema>;
export type SyncBatchInput = z.infer<typeof syncBatchSchema>;
export type SyncPullQueryInput = z.infer<typeof syncPullQuerySchema>;
