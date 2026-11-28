import test from 'node:test';
import assert from 'node:assert/strict';
import {
  DEFAULT_VINEYARD_PARCELS,
  computeIrrigationOverviewMetrics,
  toggleParcelIrrigationStatus,
  updateParcelIrrigationConfig,
  registerNewIrrigationShift,
  buildIrrigationDashboardStateMap
} from './irrigation_logic_contract.mjs';

const HOY = '2026-11-28T12:00:00-04:00';

test('SPEC-007 [RF-07.1, RF-07.2]: computeIrrigationOverviewMetrics calcula 1 de 3 zonas activas, 62% de humedad promedio y próximo turno 18:30 con parámetro hoy', () => {
  const metrics = computeIrrigationOverviewMetrics(DEFAULT_VINEYARD_PARCELS, HOY);
  assert.equal(metrics.activeZonesCount, 1);
  assert.equal(metrics.totalZonesCount, 3);
  assert.equal(metrics.averageSoilMoisturePercent, 62);
  assert.equal(metrics.nextScheduledShiftLabel, '18:30');
  assert.equal(metrics.evaluatedAtIso, HOY);
});

test('SPEC-007 [RF-07.3]: toggleParcelIrrigationStatus alterna entre Activo y En pausa actualizando zonas activas', () => {
  const activeParcel = DEFAULT_VINEYARD_PARCELS[0]; // Activo
  const paused = toggleParcelIrrigationStatus(activeParcel, HOY);
  assert.equal(paused.status, 'en_pausa');
  assert.equal(paused.statusBadgeLabel, 'En pausa');
  assert.equal(paused.lastActionAtIso, HOY);

  const resumed = toggleParcelIrrigationStatus(paused, HOY);
  assert.equal(resumed.status, 'activo');
  assert.equal(resumed.statusBadgeLabel, 'Activo');
});

test('SPEC-007 [RF-07.4]: updateParcelIrrigationConfig y registerNewIrrigationShift actualizan lámina, horario y agregan nuevos turnos', () => {
  const configured = updateParcelIrrigationConfig(
    DEFAULT_VINEYARD_PARCELS[1],
    15.0,
    'Hoy 19:00',
    '45 min',
    HOY
  );
  assert.equal(configured.waterDepthMm, 15.0);
  assert.equal(configured.nextExecutionLabel, 'Hoy 19:00');
  assert.equal(configured.updatedAtIso, HOY);

  const updatedList = registerNewIrrigationShift(
    DEFAULT_VINEYARD_PARCELS,
    {
      blockName: 'Cuartel Oeste',
      grapeVariety: 'Syrah',
      lotSector: 'Sector D · Goteo',
      waterDepthMm: 14.0,
      nextExecutionLabel: 'Hoy 20:00'
    },
    HOY
  );
  assert.equal(updatedList.length, 4);

  const stateMap = buildIrrigationDashboardStateMap(updatedList, 'NONE', null, HOY);
  assert.equal(stateMap.overviewPanel.totalZonesCount, 4);
  assert.equal(stateMap.parcelCards.length, 4);
});
