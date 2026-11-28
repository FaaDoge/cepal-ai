import {
  db,
  getPrismaClient,
  LotRecord,
  memoryStore,
  ZoneRecord
} from '../config/prisma';
import {
  ensureDefaultLots,
  hasDuplicateZoneName,
  normalizeEntityName
} from '../domain/zone.rules';
import { CreateLotInput, CreateZoneInput } from '../schemas/zone.schema';
import { ConflictError, NotFoundError } from '../utils/errors';

export interface ZoneWithLotsDTO extends ZoneRecord {
  lots: LotRecord[];
}

export class ZoneService {
  /**
   * RF-10 a RF-13: Crea una zona/cuartel de forma idempotente por (userId, clientId),
   * verifica unicidad de nombre dentro del agricultor y crea el lote por defecto si no se proveen lotes.
   */
  public static async createZoneIdempotent(
    userId: string,
    input: CreateZoneInput
  ): Promise<{ zone: ZoneWithLotsDTO; isIdempotentHit: boolean }> {
    // 1. Verificar idempotencia por (userId, clientId)
    const existingByClientId = await this.findByUserAndClientId(userId, input.clientId);
    if (existingByClientId) {
      return { zone: existingByClientId, isIdempotentHit: true };
    }

    // 2. Normalizar nombre y verificar colisión dentro del mismo agricultor
    const cleanName = normalizeEntityName(input.name);
    const farmerZones = await this.listZonesByFarmer(userId);
    const existingNames = farmerZones.map((z) => z.name);

    if (hasDuplicateZoneName(existingNames, cleanName)) {
      throw new ConflictError(
        `Ya tienes una zona o cuartel activo registrado con el nombre "${cleanName}"`
      );
    }

    // 3. Preparar lotes (Lote 1 por defecto si no vienen lotes)
    const lotsDraft = ensureDefaultLots(input.clientId, input.lots);
    const now = new Date();

    if (db.isMemory) {
      const zoneId = db.newId();
      const zoneRecord: ZoneRecord = {
        id: zoneId,
        clientId: input.clientId,
        userId,
        name: cleanName,
        variety: input.variety ?? null,
        sector: input.sector ?? null,
        surfaceHa: input.surfaceHa ?? null,
        isActive: true,
        createdAt: now,
        updatedAt: now
      };
      memoryStore.zones.push(zoneRecord);

      const createdLots: LotRecord[] = lotsDraft.map((lotDraft) => {
        const lotRecord: LotRecord = {
          id: db.newId(),
          clientId: lotDraft.clientId,
          zoneId,
          userId,
          name: lotDraft.name,
          isActive: true,
          createdAt: now,
          updatedAt: now
        };
        memoryStore.lots.push(lotRecord);
        return lotRecord;
      });

      return {
        zone: { ...zoneRecord, lots: createdLots },
        isIdempotentHit: false
      };
    }

    const createdZone = await getPrismaClient().zone.create({
      data: {
        clientId: input.clientId,
        userId,
        name: cleanName,
        variety: input.variety ?? null,
        sector: input.sector ?? null,
        surfaceHa: input.surfaceHa ?? null,
        lots: {
          create: lotsDraft.map((lotDraft) => ({
            clientId: lotDraft.clientId,
            userId,
            name: lotDraft.name
          }))
        }
      },
      include: { lots: true }
    });

    return {
      zone: createdZone,
      isIdempotentHit: false
    };
  }

  /**
   * RF-14: Lista únicamente las zonas y lotes pertenecientes al agricultor autenticado.
   */
  public static async listZonesByFarmer(userId: string): Promise<ZoneWithLotsDTO[]> {
    if (db.isMemory) {
      return memoryStore.zones
        .filter((z) => z.userId === userId && z.isActive)
        .map((z) => ({
          ...z,
          lots: memoryStore.lots.filter((l) => l.zoneId === z.id && l.isActive)
        }));
    }

    return getPrismaClient().zone.findMany({
      where: { userId, isActive: true },
      include: { lots: { where: { isActive: true }, orderBy: { createdAt: 'asc' } } },
      orderBy: { createdAt: 'asc' }
    });
  }

  /**
   * RF-09 / RF-15: Obtiene el detalle de una zona verificando propiedad estricta (404 si es ajena).
   */
  public static async getZoneByIdForFarmer(
    userId: string,
    zoneId: string
  ): Promise<ZoneWithLotsDTO> {
    if (db.isMemory) {
      const zone = memoryStore.zones.find(
        (z) => z.id === zoneId && z.userId === userId && z.isActive
      );
      if (!zone) {
        throw new NotFoundError('La zona o cuartel solicitado no fue encontrado');
      }
      const lots = memoryStore.lots.filter((l) => l.zoneId === zone.id && l.isActive);
      return { ...zone, lots };
    }

    const zone = await getPrismaClient().zone.findFirst({
      where: { id: zoneId, userId, isActive: true },
      include: { lots: { where: { isActive: true }, orderBy: { createdAt: 'asc' } } }
    });

    if (!zone) {
      throw new NotFoundError('La zona o cuartel solicitado no fue encontrado');
    }
    return zone;
  }

  /**
   * RF-09 / RF-12 / RF-16: Crea un lote adicional dentro de una zona propia de forma idempotente.
   */
  public static async createLotIdempotent(
    userId: string,
    zoneId: string,
    input: CreateLotInput
  ): Promise<{ lot: LotRecord; isIdempotentHit: boolean }> {
    const zone = await this.getZoneByIdForFarmer(userId, zoneId);

    // 1. Verificar idempotencia por (userId, clientId)
    if (db.isMemory) {
      const existingLot = memoryStore.lots.find(
        (l) => l.userId === userId && l.clientId === input.clientId
      );
      if (existingLot) {
        return { lot: existingLot, isIdempotentHit: true };
      }
    } else {
      const existingLot = await getPrismaClient().lot.findUnique({
        where: { userId_clientId: { userId, clientId: input.clientId } }
      });
      if (existingLot) {
        return { lot: existingLot, isIdempotentHit: true };
      }
    }

    // 2. Verificar colisión de nombre de lote dentro de la misma zona
    const cleanLotName = normalizeEntityName(input.name);
    const existingLotNames = zone.lots.map((l) => l.name);
    if (hasDuplicateZoneName(existingLotNames, cleanLotName)) {
      throw new ConflictError(
        `Ya existe un lote con el nombre "${cleanLotName}" en esta zona`
      );
    }

    const now = new Date();
    if (db.isMemory) {
      const newLot: LotRecord = {
        id: db.newId(),
        clientId: input.clientId,
        zoneId: zone.id,
        userId,
        name: cleanLotName,
        isActive: true,
        createdAt: now,
        updatedAt: now
      };
      memoryStore.lots.push(newLot);
      return { lot: newLot, isIdempotentHit: false };
    }

    const createdLot = await getPrismaClient().lot.create({
      data: {
        clientId: input.clientId,
        zoneId: zone.id,
        userId,
        name: cleanLotName
      }
    });

    return { lot: createdLot, isIdempotentHit: false };
  }

  private static async findByUserAndClientId(
    userId: string,
    clientId: string
  ): Promise<ZoneWithLotsDTO | null> {
    if (db.isMemory) {
      const zone = memoryStore.zones.find(
        (z) => z.userId === userId && z.clientId === clientId
      );
      if (!zone) return null;
      const lots = memoryStore.lots.filter((l) => l.zoneId === zone.id);
      return { ...zone, lots };
    }

    return getPrismaClient().zone.findUnique({
      where: { userId_clientId: { userId, clientId } },
      include: { lots: true }
    });
  }
}
