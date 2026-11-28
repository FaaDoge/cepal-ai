import { IrrigationStatusType } from '../config/prisma';
import { BadRequestError, ConflictError } from '../utils/errors';

export type IrrigationSpanishLabel = 'Programado' | 'Activo' | 'En pausa' | 'Finalizado';
export type IrrigationTransitionAction = 'START' | 'PAUSE' | 'COMPLETE';

const STATUS_TO_LABEL: Record<IrrigationStatusType, IrrigationSpanishLabel> = {
  SCHEDULED: 'Programado',
  ACTIVE: 'Activo',
  PAUSED: 'En pausa',
  COMPLETED: 'Finalizado'
};

const INPUT_TO_STATUS: Record<string, IrrigationStatusType> = {
  scheduled: 'SCHEDULED',
  programado: 'SCHEDULED',
  active: 'ACTIVE',
  activo: 'ACTIVE',
  paused: 'PAUSED',
  'en pausa': 'PAUSED',
  en_pausa: 'PAUSED',
  completed: 'COMPLETED',
  finalizado: 'COMPLETED'
};

/**
 * PB-18: Mapea el código de estado técnico a la etiqueta oficial en español para las vistas.
 */
export function mapStatusToSpanishLabel(
  status: IrrigationStatusType
): IrrigationSpanishLabel {
  return STATUS_TO_LABEL[status];
}

/**
 * Convierte un estado recibido en inglés o español al enum técnico.
 */
export function parseIrrigationStatusInput(input?: string): IrrigationStatusType {
  if (!input) return 'SCHEDULED';
  const normalized = input.trim().toLowerCase();
  const mapped = INPUT_TO_STATUS[normalized];
  if (!mapped) {
    throw new BadRequestError(
      `Estado de riego inválido "${input}". Valores permitidos: Programado, Activo, En pausa, Finalizado`
    );
  }
  return mapped;
}

/**
 * RF-05 a RF-11: Valida la máquina de estados del turno de riego e impide modificar turnos Finalizados.
 */
export function validateStateTransition(
  currentStatus: IrrigationStatusType,
  action: IrrigationTransitionAction
): IrrigationStatusType {
  if (currentStatus === 'COMPLETED') {
    throw new ConflictError(
      'Un turno de riego finalizado es inmutable y no puede modificarse'
    );
  }

  switch (action) {
    case 'START':
      if (currentStatus === 'SCHEDULED' || currentStatus === 'PAUSED' || currentStatus === 'ACTIVE') {
        return 'ACTIVE';
      }
      break;
    case 'PAUSE':
      if (currentStatus !== 'ACTIVE') {
        throw new ConflictError(
          'Solo se puede pausar un turno de riego que esté activo'
        );
      }
      return 'PAUSED';
    case 'COMPLETE':
      if (currentStatus === 'ACTIVE' || currentStatus === 'PAUSED') {
        return 'COMPLETED';
      }
      throw new ConflictError(
        'No se puede finalizar un turno programado que aún no ha sido iniciado'
      );
  }

  throw new ConflictError(
    `Transición de riego no permitida desde ${currentStatus} con acción ${action}`
  );
}

/**
 * RF-09 / RF-10: Verifica que al finalizar un turno exista lámina de riego > 0 mm y coherencia temporal.
 */
export function validateCompletionRequirements(
  waterDepthMm?: number | null,
  startedAt?: Date | null,
  completedAt?: Date | null
): void {
  if (waterDepthMm === undefined || waterDepthMm === null) {
    throw new BadRequestError(
      'Para finalizar un turno es obligatorio registrar la lámina de riego en milímetros (mm)'
    );
  }

  if (typeof waterDepthMm !== 'number' || Number.isNaN(waterDepthMm) || waterDepthMm <= 0) {
    throw new BadRequestError(
      'La lámina de riego en milímetros (mm) debe ser un valor mayor a 0'
    );
  }

  if (startedAt && completedAt && completedAt.getTime() < startedAt.getTime()) {
    throw new BadRequestError(
      'La fecha de finalización del riego no puede ser anterior a la fecha de inicio'
    );
  }
}
