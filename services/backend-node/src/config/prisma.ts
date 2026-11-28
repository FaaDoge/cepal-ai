import crypto from 'crypto';
import { PrismaClient } from '@prisma/client';
import { env } from './env';

export interface UserRecord {
  id: string;
  email: string;
  name: string | null;
  passwordHash: string;
  createdAt: Date;
  updatedAt: Date;
}

export interface LotRecord {
  id: string;
  clientId: string;
  zoneId: string;
  userId: string;
  name: string;
  isActive: boolean;
  createdAt: Date;
  updatedAt: Date;
}

export interface ZoneRecord {
  id: string;
  clientId: string;
  userId: string;
  name: string;
  variety: string | null;
  sector: string | null;
  surfaceHa: number | null;
  isActive: boolean;
  createdAt: Date;
  updatedAt: Date;
}

export type IrrigationStatusType = 'SCHEDULED' | 'ACTIVE' | 'PAUSED' | 'COMPLETED';

export interface IrrigationShiftRecord {
  id: string;
  clientId: string;
  userId: string;
  zoneId: string;
  lotId: string;
  status: IrrigationStatusType;
  waterDepthMm: number | null;
  scheduledAt: Date | null;
  startedAt: Date | null;
  pausedAt: Date | null;
  completedAt: Date | null;
  timezoneOffset: string;
  notes: string | null;
  createdAt: Date;
  updatedAt: Date;
}

export type RiskLevelType = 'LOW' | 'MEDIUM' | 'HIGH' | 'CRITICAL';

export interface PhytosanitaryEvaluationRecord {
  id: string;
  clientId: string;
  userId: string;
  zoneId: string;
  lotId: string;
  diseaseName: string;
  confidencePct: number;
  riskLevel: RiskLevelType;
  verdict: string;
  imageRef: string | null;
  evaluatedAt: Date;
  timezoneOffset: string;
  createdAt: Date;
}

class InMemoryStore {
  public users: UserRecord[] = [];
  public zones: ZoneRecord[] = [];
  public lots: LotRecord[] = [];
  public irrigations: IrrigationShiftRecord[] = [];
  public evaluations: PhytosanitaryEvaluationRecord[] = [];

  public reset(): void {
    this.users = [];
    this.zones = [];
    this.lots = [];
    this.irrigations = [];
    this.evaluations = [];
  }
}

export const memoryStore = new InMemoryStore();

const useInMemory =
  (env.NODE_ENV === 'test' || Boolean(process.env.VITEST)) &&
  process.env.TEST_USE_POSTGRES !== 'true';

let prismaClientInstance: PrismaClient | null = null;

export function getPrismaClient(): PrismaClient {
  if (!prismaClientInstance) {
    prismaClientInstance = new PrismaClient();
  }
  return prismaClientInstance;
}

export async function resetDatabase(): Promise<void> {
  if (useInMemory) {
    memoryStore.reset();
    return;
  }
  const client = getPrismaClient();
  await client.$executeRawUnsafe(
    'TRUNCATE TABLE "lots", "zones", "users" RESTART IDENTITY CASCADE;'
  );
}

export const db = {
  get isMemory(): boolean {
    return useInMemory;
  },
  newId(): string {
    return crypto.randomUUID();
  }
};
