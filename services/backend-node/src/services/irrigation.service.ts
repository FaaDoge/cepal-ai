import {
  db,
  getPrismaClient,
  IrrigationShiftRecord,
  IrrigationStatusType,
  memoryStore
} from '../config/prisma';
import {
  IrrigationSpanishLabel,
  mapStatusToSpanishLabel,
  parseIrrigationStatusInput,
  validateCompletionRequirements,
  validateStateTransition
} from '../domain/irrigation.rules';
import {
  CompleteIrrigationInput,
  CreateIrrigationInput,
  QueryIrrigationInput,
  TransitionTimestampInput
} from '../schemas/irrigation.schema';
import { NotFoundError } from '../utils/errors';

export interface IrrigationShiftDTO extends IrrigationShiftRecord {
  statusLabel: IrrigationSpanishLabel;
  zoneName?: string;
  lotName?: string;
}

export class IrrigationService {
  private static enrichShift(
    shift: IrrigationShiftRecord,
    zoneName?: string,
    lotName?: string
  ): IrrigationShiftDTO {
    const foundZone =
      zoneName ??
      (db.isMemory
        ? memoryStore.zones.find((z) => z.id === shift.zoneId)?.name
        : undefined);
    const foundLot =
      lotName ??
      (db.isMemory
        ? memoryStore.lots.find((l) => l.id === shift.lotId)?.name
        : undefined);

    return {
      ...shift,
      statusLabel: mapStatusToSpanishLabel(shift.status),
      ...(foundZone ? { zoneName: foundZone } : {}),
      ...(foundLot ? { lotName: foundLot } : {})
    };
  }

  private static async verifyZoneAndLotOwnership(
    userId: string,
    zoneId: string,
    lotId: string
  ): Promise<{ zoneName: string; lotName: string }> {
    if (db.isMemory) {
      const zone = memoryStore.zones.find(
        (z) => z.id === zoneId && z.userId === userId && z.isActive
      );
      const lot = memoryStore.lots.find(
        (l) => l.id === lotId && l.zoneId === zoneId && l.userId === userId && l.isActive
      );
      if (!zone || !lot) {
        throw new NotFoundError(
          'La zona o lote indicado no existe o no pertenece al agricultor'
        );
      }
      return { zoneName: zone.name, lotName: lot.name };
    }

    const lot = await getPrismaClient().lot.findFirst({
      where: { id: lotId, zoneId, userId, isActive: true },
      include: { zone: true }
    });
    if (!lot) {
      throw new NotFoundError(
        'La zona o lote indicado no existe o no pertenece al agricultor'
      );
    }
    return { zoneName: lot.zone.name, lotName: lot.name };
  }

  /**
   * RF-01 a RF-04 / RF-12: Crea un turno de riego de manera idempotente por (userId, clientId).
   * Nunca sobrescribe registros históricos previos del lote.
   */
  public static async createShiftIdempotent(
    userId: string,
    input: CreateIrrigationInput
  ): Promise<{ irrigation: IrrigationShiftDTO; isIdempotentHit: boolean }> {
    const existing = await this.findByUserAndClientId(userId, input.clientId);
    if (existing) {
      return { irrigation: this.enrichShift(existing), isIdempotentHit: true };
    }

    const { zoneName, lotName } = await this.verifyZoneAndLotOwnership(
      userId,
      input.zoneId,
      input.lotId
    );

    const status = parseIrrigationStatusInput(input.status);
    const now = new Date();
    const scheduledAt = input.scheduledAt ? new Date(input.scheduledAt) : now;
    const startedAt = input.startedAt
      ? new Date(input.startedAt)
      : status === 'ACTIVE' || status === 'COMPLETED'
      ? now
      : null;
    const pausedAt = input.pausedAt
      ? new Date(input.pausedAt)
      : status === 'PAUSED'
      ? now
      : null;
    const completedAt = input.completedAt
      ? new Date(input.completedAt)
      : status === 'COMPLETED'
      ? now
      : null;

    if (status === 'COMPLETED') {
      validateCompletionRequirements(input.waterDepthMm, startedAt, completedAt);
    }

    if (db.isMemory) {
      const record: IrrigationShiftRecord = {
        id: db.newId(),
        clientId: input.clientId,
        userId,
        zoneId: input.zoneId,
        lotId: input.lotId,
        status,
        waterDepthMm: input.waterDepthMm ?? null,
        scheduledAt,
        startedAt,
        pausedAt,
        completedAt,
        timezoneOffset: input.timezoneOffset ?? '-04:00',
        notes: input.notes ?? null,
        createdAt: now,
        updatedAt: now
      };
      memoryStore.irrigations.push(record);
      return {
        irrigation: this.enrichShift(record, zoneName, lotName),
        isIdempotentHit: false
      };
    }

    const created = await getPrismaClient().irrigationShift.create({
      data: {
        clientId: input.clientId,
        userId,
        zoneId: input.zoneId,
        lotId: input.lotId,
        status,
        waterDepthMm: input.waterDepthMm ?? null,
        scheduledAt,
        startedAt,
        pausedAt,
        completedAt,
        timezoneOffset: input.timezoneOffset ?? '-04:00',
        notes: input.notes ?? null
      }
    });

    return {
      irrigation: this.enrichShift(created, zoneName, lotName),
      isIdempotentHit: false
    };
  }

  /**
   * RF-05: Inicia o reanuda un turno de riego propio.
   */
  public static async startShift(
    userId: string,
    shiftId: string,
    input: TransitionTimestampInput
  ): Promise<IrrigationShiftDTO> {
    const shift = await this.getShiftOwnedOrThrow(userId, shiftId);
    const nextStatus = validateStateTransition(shift.status, 'START');
    const eventTime = input.timestamp ? new Date(input.timestamp) : new Date();
    const startedAt = shift.startedAt ?? eventTime;

    return this.updateShiftRecord(shift.id, {
      status: nextStatus,
      startedAt,
      notes: input.notes ?? shift.notes
    });
  }

  /**
   * RF-06 / RF-07: Pausa un turno de riego activo propio.
   */
  public static async pauseShift(
    userId: string,
    shiftId: string,
    input: TransitionTimestampInput
  ): Promise<IrrigationShiftDTO> {
    const shift = await this.getShiftOwnedOrThrow(userId, shiftId);
    const nextStatus = validateStateTransition(shift.status, 'PAUSE');
    const pausedAt = input.timestamp ? new Date(input.timestamp) : new Date();

    return this.updateShiftRecord(shift.id, {
      status: nextStatus,
      pausedAt,
      notes: input.notes ?? shift.notes
    });
  }

  /**
   * RF-08 a RF-11: Finaliza un turno activo o en pausa registrando su lámina en mm y tornándolo inmutable.
   */
  public static async completeShift(
    userId: string,
    shiftId: string,
    input: CompleteIrrigationInput
  ): Promise<IrrigationShiftDTO> {
    const shift = await this.getShiftOwnedOrThrow(userId, shiftId);
    const nextStatus = validateStateTransition(shift.status, 'COMPLETE');
    const completedAt = input.timestamp ? new Date(input.timestamp) : new Date();
    const finalWaterDepthMm = input.waterDepthMm ?? shift.waterDepthMm;

    validateCompletionRequirements(finalWaterDepthMm, shift.startedAt, completedAt);

    return this.updateShiftRecord(shift.id, {
      status: nextStatus,
      waterDepthMm: finalWaterDepthMm,
      completedAt,
      notes: input.notes ?? shift.notes
    });
  }

  /**
   * RF-13 (PB-18): Consulta el estado actual de los riegos vigentes (Activo, En pausa, Programado).
   */
  public static async listCurrentShifts(
    userId: string,
    filters?: QueryIrrigationInput
  ): Promise<IrrigationShiftDTO[]> {
    const all = await this.listShiftsForFarmer(userId, filters);
    return all.filter(
      (s) => s.status === 'ACTIVE' || s.status === 'PAUSED' || s.status === 'SCHEDULED'
    );
  }

  /**
   * RF-14 (PB-19): Consulta el historial de riegos del agricultor sin sobrescritura.
   */
  public static async listHistoryShifts(
    userId: string,
    filters?: QueryIrrigationInput
  ): Promise<IrrigationShiftDTO[]> {
    return this.listShiftsForFarmer(userId, filters);
  }

  /**
   * Soporte para sincronización offline por lotes (004-sync-offline RF-05):
   * Si el turno no existe, lo crea; si ya existe y aún no estaba Finalizado y el lote reporta un avance de estado, lo actualiza.
   */
  public static async upsertFromOfflineSync(
    userId: string,
    input: CreateIrrigationInput
  ): Promise<{
    irrigation: IrrigationShiftDTO;
    syncStatus: 'created' | 'updated' | 'idempotent_already_synced';
  }> {
    const existing = await this.findByUserAndClientId(userId, input.clientId);
    if (!existing) {
      const { irrigation } = await this.createShiftIdempotent(userId, input);
      return { irrigation, syncStatus: 'created' };
    }

    const incomingStatus = parseIrrigationStatusInput(input.status);
    if (existing.status === 'COMPLETED' || existing.status === incomingStatus) {
      return {
        irrigation: this.enrichShift(existing),
        syncStatus: 'idempotent_already_synced'
      };
    }

    // Avanzar estado si el lote offline trae una evolución válida
    const now = new Date();
    const startedAt = input.startedAt
      ? new Date(input.startedAt)
      : existing.startedAt ?? now;
    const completedAt = input.completedAt
      ? new Date(input.completedAt)
      : incomingStatus === 'COMPLETED'
      ? now
      : existing.completedAt;
    const waterDepthMm = input.waterDepthMm ?? existing.waterDepthMm;

    if (incomingStatus === 'COMPLETED') {
      validateCompletionRequirements(waterDepthMm, startedAt, completedAt);
    }

    const updated = await this.updateShiftRecord(existing.id, {
      status: incomingStatus,
      waterDepthMm,
      startedAt,
      pausedAt: input.pausedAt ? new Date(input.pausedAt) : existing.pausedAt,
      completedAt,
      notes: input.notes ?? existing.notes
    });

    return { irrigation: updated, syncStatus: 'updated' };
  }

  private static async listShiftsForFarmer(
    userId: string,
    filters?: QueryIrrigationInput
  ): Promise<IrrigationShiftDTO[]> {
    const statusFilter = filters?.status
      ? parseIrrigationStatusInput(filters.status)
      : undefined;
    const fromDate = filters?.from ? new Date(filters.from) : undefined;
    const toDate = filters?.to ? new Date(filters.to) : undefined;

    if (db.isMemory) {
      return memoryStore.irrigations
        .filter((s) => {
          if (s.userId !== userId) return false;
          if (filters?.zoneId && s.zoneId !== filters.zoneId) return false;
          if (filters?.lotId && s.lotId !== filters.lotId) return false;
          if (statusFilter && s.status !== statusFilter) return false;
          const refTime = s.completedAt ?? s.startedAt ?? s.createdAt;
          if (fromDate && refTime < fromDate) return false;
          if (toDate && refTime > toDate) return false;
          return true;
        })
        .sort((a, b) => {
          const timeA = (a.completedAt ?? a.startedAt ?? a.createdAt).getTime();
          const timeB = (b.completedAt ?? b.startedAt ?? b.createdAt).getTime();
          return timeB - timeA;
        })
        .map((s) => this.enrichShift(s));
    }

    const rows = await getPrismaClient().irrigationShift.findMany({
      where: {
        userId,
        ...(filters?.zoneId ? { zoneId: filters.zoneId } : {}),
        ...(filters?.lotId ? { lotId: filters.lotId } : {}),
        ...(statusFilter ? { status: statusFilter } : {}),
        ...(fromDate || toDate
          ? {
              createdAt: {
                ...(fromDate ? { gte: fromDate } : {}),
                ...(toDate ? { lte: toDate } : {})
              }
            }
          : {})
      },
      include: { zone: true, lot: true },
      orderBy: { createdAt: 'desc' }
    });

    return rows.map((r) => this.enrichShift(r, r.zone.name, r.lot.name));
  }

  private static async getShiftOwnedOrThrow(
    userId: string,
    shiftId: string
  ): Promise<IrrigationShiftRecord> {
    if (db.isMemory) {
      const shift = memoryStore.irrigations.find(
        (s) => s.id === shiftId && s.userId === userId
      );
      if (!shift) {
        throw new NotFoundError('El turno de riego solicitado no fue encontrado');
      }
      return shift;
    }

    const shift = await getPrismaClient().irrigationShift.findFirst({
      where: { id: shiftId, userId }
    });
    if (!shift) {
      throw new NotFoundError('El turno de riego solicitado no fue encontrado');
    }
    return shift;
  }

  private static async findByUserAndClientId(
    userId: string,
    clientId: string
  ): Promise<IrrigationShiftRecord | null> {
    if (db.isMemory) {
      return (
        memoryStore.irrigations.find(
          (s) => s.userId === userId && s.clientId === clientId
        ) ?? null
      );
    }

    return getPrismaClient().irrigationShift.findUnique({
      where: { userId_clientId: { userId, clientId } }
    });
  }

  private static async updateShiftRecord(
    shiftId: string,
    updates: Partial<
      Pick<
        IrrigationShiftRecord,
        'status' | 'waterDepthMm' | 'startedAt' | 'pausedAt' | 'completedAt' | 'notes'
      >
    >
  ): Promise<IrrigationShiftDTO> {
    const now = new Date();
    if (db.isMemory) {
      const idx = memoryStore.irrigations.findIndex((s) => s.id === shiftId);
      if (idx === -1) {
        throw new NotFoundError('El turno de riego solicitado no fue encontrado');
      }
      const updated: IrrigationShiftRecord = {
        ...memoryStore.irrigations[idx],
        ...updates,
        updatedAt: now
      };
      memoryStore.irrigations[idx] = updated;
      return this.enrichShift(updated);
    }

    const updated = await getPrismaClient().irrigationShift.update({
      where: { id: shiftId },
      data: updates,
      include: { zone: true, lot: true }
    });

    return this.enrichShift(updated, updated.zone.name, updated.lot.name);
  }
}
