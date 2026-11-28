import {
  db,
  getPrismaClient,
  memoryStore,
  PhytosanitaryEvaluationRecord
} from '../config/prisma';
import {
  buildDefaultVerdict,
  mapRiskLevelToSpanish,
  normalizeConfidencePct,
  parseRiskLevelInput,
  RiskLevelSpanishLabel
} from '../domain/phytosanitary.rules';
import {
  CreateEvaluationInput,
  QueryEvaluationsInput
} from '../schemas/phytosanitary.schema';
import { NotFoundError } from '../utils/errors';

export interface PhytosanitaryEvaluationDTO extends PhytosanitaryEvaluationRecord {
  riskLevelLabel: RiskLevelSpanishLabel;
  zoneName?: string;
  lotName?: string;
}

export class PhytosanitaryService {
  private static enrichEvaluation(
    record: PhytosanitaryEvaluationRecord,
    zoneName?: string,
    lotName?: string
  ): PhytosanitaryEvaluationDTO {
    const foundZone =
      zoneName ??
      (db.isMemory
        ? memoryStore.zones.find((z) => z.id === record.zoneId)?.name
        : undefined);
    const foundLot =
      lotName ??
      (db.isMemory
        ? memoryStore.lots.find((l) => l.id === record.lotId)?.name
        : undefined);

    return {
      ...record,
      riskLevelLabel: mapRiskLevelToSpanish(record.riskLevel),
      ...(foundZone ? { zoneName: foundZone } : {}),
      ...(foundLot ? { lotName: foundLot } : {})
    };
  }

  /**
   * RF-01 a RF-07: Registra una evaluación fitosanitaria generada por el módulo diagnosticador IA
   * de manera idempotente por (userId, clientId) e inmutable (append-only).
   */
  public static async recordEvaluationIdempotent(
    userId: string,
    input: CreateEvaluationInput
  ): Promise<{ evaluation: PhytosanitaryEvaluationDTO; isIdempotentHit: boolean }> {
    const existing = await this.findByUserAndClientId(userId, input.clientId);
    if (existing) {
      return {
        evaluation: this.enrichEvaluation(existing),
        isIdempotentHit: true
      };
    }

    // Verificar pertenencia de zona y lote al agricultor
    let zoneName: string;
    let lotName: string;

    if (db.isMemory) {
      const zone = memoryStore.zones.find(
        (z) => z.id === input.zoneId && z.userId === userId && z.isActive
      );
      const lot = memoryStore.lots.find(
        (l) =>
          l.id === input.lotId &&
          l.zoneId === input.zoneId &&
          l.userId === userId &&
          l.isActive
      );
      if (!zone || !lot) {
        throw new NotFoundError(
          'La zona o lote indicado no existe o no pertenece al agricultor'
        );
      }
      zoneName = zone.name;
      lotName = lot.name;
    } else {
      const lot = await getPrismaClient().lot.findFirst({
        where: { id: input.lotId, zoneId: input.zoneId, userId, isActive: true },
        include: { zone: true }
      });
      if (!lot) {
        throw new NotFoundError(
          'La zona o lote indicado no existe o no pertenece al agricultor'
        );
      }
      zoneName = lot.zone.name;
      lotName = lot.name;
    }

    const riskLevel = parseRiskLevelInput(input.riskLevel);
    const confidencePct = normalizeConfidencePct(input.confidencePct);
    const cleanDisease = input.diseaseName.trim();
    const verdict =
      input.verdict && input.verdict.trim().length > 0
        ? input.verdict.trim()
        : buildDefaultVerdict(cleanDisease, riskLevel, confidencePct);
    const now = new Date();
    const evaluatedAt = input.evaluatedAt ? new Date(input.evaluatedAt) : now;

    if (db.isMemory) {
      const record: PhytosanitaryEvaluationRecord = {
        id: db.newId(),
        clientId: input.clientId,
        userId,
        zoneId: input.zoneId,
        lotId: input.lotId,
        diseaseName: cleanDisease,
        confidencePct,
        riskLevel,
        verdict,
        imageRef: input.imageRef ?? null,
        evaluatedAt,
        timezoneOffset: input.timezoneOffset ?? '-04:00',
        createdAt: now
      };
      memoryStore.evaluations.push(record);
      return {
        evaluation: this.enrichEvaluation(record, zoneName, lotName),
        isIdempotentHit: false
      };
    }

    const created = await getPrismaClient().phytosanitaryEvaluation.create({
      data: {
        clientId: input.clientId,
        userId,
        zoneId: input.zoneId,
        lotId: input.lotId,
        diseaseName: cleanDisease,
        confidencePct,
        riskLevel,
        verdict,
        imageRef: input.imageRef ?? null,
        evaluatedAt,
        timezoneOffset: input.timezoneOffset ?? '-04:00'
      }
    });

    return {
      evaluation: this.enrichEvaluation(created, zoneName, lotName),
      isIdempotentHit: false
    };
  }

  /**
   * RF-08: Lista el historial de evaluaciones fitosanitarias del agricultor ordenadas por evaluatedAt DESC.
   */
  public static async listEvaluationsForFarmer(
    userId: string,
    filters?: QueryEvaluationsInput
  ): Promise<PhytosanitaryEvaluationDTO[]> {
    const riskFilter = filters?.riskLevel
      ? parseRiskLevelInput(filters.riskLevel)
      : undefined;
    const fromDate = filters?.from ? new Date(filters.from) : undefined;
    const toDate = filters?.to ? new Date(filters.to) : undefined;

    if (db.isMemory) {
      return memoryStore.evaluations
        .filter((e) => {
          if (e.userId !== userId) return false;
          if (filters?.zoneId && e.zoneId !== filters.zoneId) return false;
          if (filters?.lotId && e.lotId !== filters.lotId) return false;
          if (riskFilter && e.riskLevel !== riskFilter) return false;
          if (fromDate && e.evaluatedAt < fromDate) return false;
          if (toDate && e.evaluatedAt > toDate) return false;
          return true;
        })
        .sort((a, b) => b.evaluatedAt.getTime() - a.evaluatedAt.getTime())
        .map((e) => this.enrichEvaluation(e));
    }

    const rows = await getPrismaClient().phytosanitaryEvaluation.findMany({
      where: {
        userId,
        ...(filters?.zoneId ? { zoneId: filters.zoneId } : {}),
        ...(filters?.lotId ? { lotId: filters.lotId } : {}),
        ...(riskFilter ? { riskLevel: riskFilter } : {}),
        ...(fromDate || toDate
          ? {
              evaluatedAt: {
                ...(fromDate ? { gte: fromDate } : {}),
                ...(toDate ? { lte: toDate } : {})
              }
            }
          : {})
      },
      include: { zone: true, lot: true },
      orderBy: { evaluatedAt: 'desc' }
    });

    return rows.map((r) => this.enrichEvaluation(r, r.zone.name, r.lot.name));
  }

  /**
   * RF-09 / RF-10: Obtiene el detalle y dictamen de una evaluación verificando propiedad estricta (404 si es ajena).
   */
  public static async getEvaluationByIdForFarmer(
    userId: string,
    evaluationId: string
  ): Promise<PhytosanitaryEvaluationDTO> {
    if (db.isMemory) {
      const found = memoryStore.evaluations.find(
        (e) => e.id === evaluationId && e.userId === userId
      );
      if (!found) {
        throw new NotFoundError('La evaluación fitosanitaria solicitada no fue encontrada');
      }
      return this.enrichEvaluation(found);
    }

    const found = await getPrismaClient().phytosanitaryEvaluation.findFirst({
      where: { id: evaluationId, userId },
      include: { zone: true, lot: true }
    });
    if (!found) {
      throw new NotFoundError('La evaluación fitosanitaria solicitada no fue encontrada');
    }
    return this.enrichEvaluation(found, found.zone.name, found.lot.name);
  }

  private static async findByUserAndClientId(
    userId: string,
    clientId: string
  ): Promise<PhytosanitaryEvaluationRecord | null> {
    if (db.isMemory) {
      return (
        memoryStore.evaluations.find(
          (e) => e.userId === userId && e.clientId === clientId
        ) ?? null
      );
    }

    return getPrismaClient().phytosanitaryEvaluation.findUnique({
      where: { userId_clientId: { userId, clientId } }
    });
  }
}
