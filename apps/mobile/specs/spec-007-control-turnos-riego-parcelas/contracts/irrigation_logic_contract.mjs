// Contrato Puro Ejecutable — SPEC-007 (HU-07: Registro y Control de Turnos de Riego por Parcelas)

export const DEFAULT_VINEYARD_PARCELS = Object.freeze([
  Object.freeze({
    parcelId: 'ZONE-1',
    blockName: 'Cuartel Norte',
    grapeVariety: 'Cabernet',
    lotSector: 'Sector A · Goteo tecnificado',
    irrigationType: 'goteo',
    status: 'activo',
    statusBadgeLabel: 'Activo',
    soilMoisturePercent: 68,
    waterDepthMm: 18.5,
    nextExecutionLabel: 'En curso',
    nextExecutionTimeOnly: '18:30'
  }),
  Object.freeze({
    parcelId: 'ZONE-2',
    blockName: 'Cuartel Sur',
    grapeVariety: 'Merlot',
    lotSector: 'Sector B · Microaspersión',
    irrigationType: 'microaspersion',
    status: 'programado',
    statusBadgeLabel: 'Programado',
    soilMoisturePercent: 54,
    waterDepthMm: 12.0,
    nextExecutionLabel: 'Hoy 18:30',
    nextExecutionTimeOnly: '18:30'
  }),
  Object.freeze({
    parcelId: 'ZONE-3',
    blockName: 'Parral Este',
    grapeVariety: 'Chardonnay',
    lotSector: 'Sector C · Goteo subterráneo',
    irrigationType: 'goteo_subterraneo',
    status: 'en_pausa',
    statusBadgeLabel: 'En pausa',
    soilMoisturePercent: 64,
    waterDepthMm: 0.0,
    nextExecutionLabel: 'Mañana 06:00',
    nextExecutionTimeOnly: '06:00'
  })
]);

export function computeIrrigationOverviewMetrics(parcelsList, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const total = Array.isArray(parcelsList) ? parcelsList.length : 0;
  let activeCount = 0;
  let moistureSum = 0;
  let nextScheduledShiftLabel = '18:30';

  for (const p of parcelsList ?? []) {
    if (p.status === 'activo') activeCount++;
    moistureSum += Number(p.soilMoisturePercent ?? 0);
    if (p.status === 'programado' && p.nextExecutionTimeOnly) {
      nextScheduledShiftLabel = p.nextExecutionTimeOnly;
    }
  }

  const averageSoilMoisturePercent = total > 0 ? Math.round(moistureSum / total) : 0;

  return Object.freeze({
    activeZonesCount: activeCount,
    totalZonesCount: total,
    activeZonesSubtitle: `de ${total} zonas activas`,
    averageSoilMoisturePercent,
    nextScheduledShiftLabel,
    evaluatedAtIso: hoy
  });
}

export function toggleParcelIrrigationStatus(parcelDto, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const isCurrentlyActive = parcelDto.status === 'activo';
  const nextStatus = isCurrentlyActive ? 'en_pausa' : 'activo';
  const nextBadgeLabel = isCurrentlyActive ? 'En pausa' : 'Activo';

  return Object.freeze({
    ...parcelDto,
    status: nextStatus,
    statusBadgeLabel: nextBadgeLabel,
    nextExecutionLabel: isCurrentlyActive ? 'En pausa' : 'En curso',
    lastActionAtIso: hoy
  });
}

export function updateParcelIrrigationConfig(
  parcelDto,
  newWaterDepthMm,
  newNextExecutionLabel,
  durationLabel,
  hoy
) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const safeDepth = Math.max(0, Math.min(100, Number(newWaterDepthMm ?? parcelDto.waterDepthMm)));
  return Object.freeze({
    ...parcelDto,
    waterDepthMm: safeDepth,
    nextExecutionLabel: newNextExecutionLabel || parcelDto.nextExecutionLabel,
    durationLabel: durationLabel || '30 min',
    updatedAtIso: hoy
  });
}

export function registerNewIrrigationShift(existingParcels, newShiftPayload, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const list = Array.isArray(existingParcels) ? existingParcels : [];
  const newParcel = Object.freeze({
    parcelId: `ZONE-${list.length + 1}`,
    blockName: newShiftPayload.blockName || 'Cuartel Nuevo',
    grapeVariety: newShiftPayload.grapeVariety || 'Vid Vinífera',
    lotSector: newShiftPayload.lotSector || 'Sector General · Goteo',
    irrigationType: newShiftPayload.irrigationType || 'goteo',
    status: 'programado',
    statusBadgeLabel: 'Programado',
    soilMoisturePercent: Number(newShiftPayload.soilMoisturePercent ?? 60),
    waterDepthMm: Number(newShiftPayload.waterDepthMm ?? 14.0),
    nextExecutionLabel: newShiftPayload.nextExecutionLabel || 'Hoy 18:30',
    nextExecutionTimeOnly: '18:30',
    createdAtIso: hoy
  });

  return Object.freeze([...list, newParcel]);
}

export function buildIrrigationDashboardStateMap(
  parcelsList,
  activeModalType,
  selectedParcelId,
  hoy
) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const overview = computeIrrigationOverviewMetrics(parcelsList, hoy);
  const parcelsById = {};
  const parcelCards = [];

  for (const p of parcelsList ?? []) {
    let badgeStyle;
    if (p.status === 'activo') {
      badgeStyle = { label: 'Activo', bg: '#D4E990', fg: '#2F3B12' };
    } else if (p.status === 'programado') {
      badgeStyle = { label: 'Programado', bg: '#FEF4E2', fg: '#7A4800' };
    } else {
      badgeStyle = { label: 'En pausa', bg: '#F3EEEB', fg: '#5E544F' };
    }

    const card = Object.freeze({
      parcelId: p.parcelId,
      headerTitle: `${p.blockName} - ${p.grapeVariety}`,
      sectorAndMethodSubtitle: p.lotSector,
      status: p.status,
      statusBadge: Object.freeze(badgeStyle),
      metrics: Object.freeze({
        moistureLabel: `${p.soilMoisturePercent}%`,
        waterDepthLabel: `${Number(p.waterDepthMm).toFixed(1)} mm`,
        nextExecutionLabel: p.nextExecutionLabel
      }),
      controls: Object.freeze({
        toggleShiftButtonLabel: 'Iniciar / Pausar',
        configureButtonLabel: 'Configurar'
      })
    });

    parcelsById[p.parcelId] = card;
    parcelCards.push(card);
  }

  return Object.freeze({
    evaluatedAtIso: hoy,
    overviewPanel: Object.freeze({
      title: 'ESTADO GENERAL DE RIEGO',
      activeZonesCount: overview.activeZonesCount,
      totalZonesCount: overview.totalZonesCount,
      activeZonesSubtitle: overview.activeZonesSubtitle,
      averageSoilMoisturePercent: overview.averageSoilMoisturePercent,
      nextShiftScheduleLabel: overview.nextScheduledShiftLabel,
      newShiftButtonLabel: 'Nuevo Turno'
    }),
    parcelCards: Object.freeze(parcelCards),
    parcelsById: Object.freeze(parcelsById),
    activeModal: Object.freeze({
      type: activeModalType || 'NONE',
      targetParcel: selectedParcelId ? parcelsById[selectedParcelId] ?? null : null
    })
  });
}
