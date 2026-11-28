import { ZodError } from 'zod';
import { logger } from '../config/logger';
import {
  computeSyncSummary,
  partitionKnownAndPendingClientIds,
  resolveParentIds,
  SyncCheckResult,
  SyncItemResult,
  SyncSummary
} from '../domain/sync.rules';
import { createIrrigationSchema } from '../schemas/irrigation.schema';
import { createEvaluationSchema } from '../schemas/phytosanitary.schema';
import {
  SyncBatchInput,
  SyncCheckInput,
  SyncPullQueryInput
} from '../schemas/sync.schema';
import { createLotSchema, createZoneSchema } from '../schemas/zone.schema';
import { IrrigationService } from './irrigation.service';
import { PhytosanitaryService } from './phytosanitary.service';
import { ZoneService } from './zone.service';

export interface SyncBatchResponseDTO {
  summary: SyncSummary;
  results: {
    zones: SyncItemResult[];
    lots: SyncItemResult[];
    irrigations: SyncItemResult[];
    phytosanitary: SyncItemResult[];
  };
}

export class SyncService {
  private static extractErrorMessage(err: unknown): string {
    if (err instanceof ZodError) {
      return err.issues[0]?.message || 'Datos inválidos en el elemento del lote';
    }
    if (err instanceof Error) {
      return err.message;
    }
    return 'Error desconocido al procesar el elemento del lote';
  }

  /**
   * RF-01 (PB-29): Verifica qué clientIds ya fueron sincronizados para este agricultor y cuáles siguen pendientes.
   */
  public static async checkPendingClientIds(
    userId: string,
    input: SyncCheckInput
  ): Promise<SyncCheckResult> {
    const knownMap = new Map<string, { serverId: string; entity: string }>();

    const zones = await ZoneService.listZonesByFarmer(userId);
    for (const z of zones) {
      knownMap.set(z.clientId, { serverId: z.id, entity: 'zone' });
      for (const l of z.lots) {
        knownMap.set(l.clientId, { serverId: l.id, entity: 'lot' });
      }
    }

    const irrigations = await IrrigationService.listHistoryShifts(userId);
    for (const i of irrigations) {
      knownMap.set(i.clientId, { serverId: i.id, entity: 'irrigation' });
    }

    const evaluations = await PhytosanitaryService.listEvaluationsForFarmer(userId);
    for (const e of evaluations) {
      knownMap.set(e.clientId, { serverId: e.id, entity: 'phytosanitary' });
    }

    return partitionKnownAndPendingClientIds(input.clientIds, knownMap);
  }

  /**
   * RF-02 a RF-07 (PB-30 a PB-35): Procesa un lote offline completo respetando orden jerárquico
   * (zonas -> lotes -> riegos -> evaluaciones fitosanitarias), idempotencia por clientId
   * y tolerancia a fallos individuales sin perder los demás registros válidos del lote.
   */
  public static async processBatchSync(
    userId: string,
    batch: SyncBatchInput
  ): Promise<SyncBatchResponseDTO> {
    const clientToServerMap = new Map<
      string,
      { serverId: string; defaultLotId?: string }
    >();

    // Pre-cargar zonas y lotes existentes del agricultor para resolver clientIds previos
    const existingZones = await ZoneService.listZonesByFarmer(userId);
    for (const z of existingZones) {
      clientToServerMap.set(z.clientId, {
        serverId: z.id,
        defaultLotId: z.lots[0]?.id
      });
      for (const l of z.lots) {
        clientToServerMap.set(l.clientId, { serverId: l.id });
      }
    }

    const results = {
      zones: [] as SyncItemResult[],
      lots: [] as SyncItemResult[],
      irrigations: [] as SyncItemResult[],
      phytosanitary: [] as SyncItemResult[]
    };

    // 1. Procesar Zonas / Cuarteles
    for (const rawZone of batch.zones ?? []) {
      const candidateClientId = String(rawZone.clientId ?? 'unknown-client-id');
      try {
        const parsed = createZoneSchema.parse(rawZone);
        const { zone, isIdempotentHit } = await ZoneService.createZoneIdempotent(
          userId,
          parsed
        );
        clientToServerMap.set(zone.clientId, {
          serverId: zone.id,
          defaultLotId: zone.lots[0]?.id
        });
        for (const l of zone.lots) {
          clientToServerMap.set(l.clientId, { serverId: l.id });
        }
        results.zones.push({
          clientId: zone.clientId,
          serverId: zone.id,
          status: isIdempotentHit ? 'idempotent_already_synced' : 'created'
        });
      } catch (err) {
        results.zones.push({
          clientId: candidateClientId,
          serverId: null,
          status: 'failed',
          error: this.extractErrorMessage(err)
        });
      }
    }

    // 2. Procesar Lotes adicionales
    for (const rawLot of batch.lots ?? []) {
      const candidateClientId = String(rawLot.clientId ?? 'unknown-client-id');
      try {
        const zoneId =
          typeof rawLot.zoneId === 'string'
            ? rawLot.zoneId
            : typeof rawLot.zoneClientId === 'string'
            ? clientToServerMap.get(rawLot.zoneClientId)?.serverId
            : undefined;
        if (!zoneId) {
          throw new Error(
            'No se pudo resolver la zona padre para el lote (zoneId o zoneClientId requerido)'
          );
        }
        const parsedLot = createLotSchema.parse(rawLot);
        const { lot, isIdempotentHit } = await ZoneService.createLotIdempotent(
          userId,
          zoneId,
          parsedLot
        );
        clientToServerMap.set(lot.clientId, { serverId: lot.id });
        results.lots.push({
          clientId: lot.clientId,
          serverId: lot.id,
          status: isIdempotentHit ? 'idempotent_already_synced' : 'created'
        });
      } catch (err) {
        results.lots.push({
          clientId: candidateClientId,
          serverId: null,
          status: 'failed',
          error: this.extractErrorMessage(err)
        });
      }
    }

    // 3. Procesar Turnos de Riego
    for (const rawShift of batch.irrigations ?? []) {
      const candidateClientId = String(rawShift.clientId ?? 'unknown-client-id');
      try {
        const resolved = resolveParentIds(
          {
            zoneId: typeof rawShift.zoneId === 'string' ? rawShift.zoneId : undefined,
            lotId: typeof rawShift.lotId === 'string' ? rawShift.lotId : undefined,
            zoneClientId:
              typeof rawShift.zoneClientId === 'string'
                ? rawShift.zoneClientId
                : undefined,
            lotClientId:
              typeof rawShift.lotClientId === 'string'
                ? rawShift.lotClientId
                : undefined
          },
          clientToServerMap
        );
        const parsedShift = createIrrigationSchema.parse({
          ...rawShift,
          zoneId: resolved.zoneId,
          lotId: resolved.lotId
        });
        const { irrigation, syncStatus } =
          await IrrigationService.upsertFromOfflineSync(userId, parsedShift);
        results.irrigations.push({
          clientId: irrigation.clientId,
          serverId: irrigation.id,
          status: syncStatus
        });
      } catch (err) {
        results.irrigations.push({
          clientId: candidateClientId,
          serverId: null,
          status: 'failed',
          error: this.extractErrorMessage(err)
        });
      }
    }

    // 4. Procesar Evaluaciones Fitosanitarias
    for (const rawEval of batch.phytosanitary ?? []) {
      const candidateClientId = String(rawEval.clientId ?? 'unknown-client-id');
      try {
        const resolved = resolveParentIds(
          {
            zoneId: typeof rawEval.zoneId === 'string' ? rawEval.zoneId : undefined,
            lotId: typeof rawEval.lotId === 'string' ? rawEval.lotId : undefined,
            zoneClientId:
              typeof rawEval.zoneClientId === 'string'
                ? rawEval.zoneClientId
                : undefined,
            lotClientId:
              typeof rawEval.lotClientId === 'string'
                ? rawEval.lotClientId
                : undefined
          },
          clientToServerMap
        );
        const parsedEval = createEvaluationSchema.parse({
          ...rawEval,
          zoneId: resolved.zoneId,
          lotId: resolved.lotId
        });
        const { evaluation, isIdempotentHit } =
          await PhytosanitaryService.recordEvaluationIdempotent(userId, parsedEval);
        results.phytosanitary.push({
          clientId: evaluation.clientId,
          serverId: evaluation.id,
          status: isIdempotentHit ? 'idempotent_already_synced' : 'created'
        });
      } catch (err) {
        results.phytosanitary.push({
          clientId: candidateClientId,
          serverId: null,
          status: 'failed',
          error: this.extractErrorMessage(err)
        });
      }
    }

    const allItems: SyncItemResult[] = [
      ...results.zones,
      ...results.lots,
      ...results.irrigations,
      ...results.phytosanitary
    ];
    const summary = computeSyncSummary(allItems);

    logger.info({ userId, summary }, 'Lote de sincronización offline procesado');
    return { summary, results };
  }

  /**
   * RF-08 (PB-36): Retorna el estado consolidado o incremental desde la fecha `since`.
   */
  public static async pullConsolidatedState(
    userId: string,
    query: SyncPullQueryInput
  ): Promise<{
    serverTimestamp: string;
    zones: Awaited<ReturnType<typeof ZoneService.listZonesByFarmer>>;
    irrigations: Awaited<ReturnType<typeof IrrigationService.listHistoryShifts>>;
    phytosanitary: Awaited<
      ReturnType<typeof PhytosanitaryService.listEvaluationsForFarmer>
    >;
  }> {
    const sinceDate = query.since ? new Date(query.since) : undefined;

    const allZones = await ZoneService.listZonesByFarmer(userId);
    const zones = sinceDate
      ? allZones.filter((z) => z.updatedAt >= sinceDate)
      : allZones;

    const irrigations = await IrrigationService.listHistoryShifts(userId, {
      from: query.since
    });

    const phytosanitary = await PhytosanitaryService.listEvaluationsForFarmer(userId, {
      from: query.since
    });

    return {
      serverTimestamp: new Date().toISOString(),
      zones,
      irrigations,
      phytosanitary
    };
  }
}
