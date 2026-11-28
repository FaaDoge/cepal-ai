import test from 'node:test';
import assert from 'node:assert/strict';
import {
  SAMPLE_MILDIU_DICTAMEN,
  toggleManagementPlanStep,
  markDictamenAsSavedLocally,
  buildBrixyContextFromDictamen,
  formatDictamenTimestampForField,
  buildDictamenReportStateMap
} from './dictamen_logic_contract.mjs';

const HOY = '2026-11-28T12:00:00-04:00';

test('SPEC-004 [RF-04.1, RF-04.2]: buildDictamenReportStateMap genera cabecera con foto (cacheWidthPx: 480), semáforo, confianza, lote y fecha respecto a hoy', () => {
  const dateInfo = formatDictamenTimestampForField('2026-11-28T09:42:00-04:00', HOY);
  assert.equal(dateInfo.isFromToday, true);
  assert.equal(dateInfo.formattedDateLabel, 'Hoy, 09:42');

  const stateMap = buildDictamenReportStateMap(SAMPLE_MILDIU_DICTAMEN, HOY);
  assert.equal(stateMap.imageHeaderCard.cacheWidthPx, 480);
  assert.equal(stateMap.imageHeaderCard.riskSemaphore.label, 'Riesgo Alto');
  assert.equal(stateMap.imageHeaderCard.confidenceBadge, '94% de confianza');
  assert.equal(stateMap.imageHeaderCard.locationBadge, 'Parcela Norte · Lote 4');
  assert.equal(stateMap.clinicalResults.commonName, 'Mildiu de la Vid');
  assert.equal(stateMap.clinicalResults.scientificName, 'Plasmopara viticola');
});

test('SPEC-004 [RF-04.3, RF-04.4]: toggleManagementPlanStep alterna pasos del Plan de Manejo Agronómico con parámetro hoy', () => {
  const updated1 = toggleManagementPlanStep(SAMPLE_MILDIU_DICTAMEN, 'STEP-01', HOY);
  assert.equal(updated1.agronomicManagementPlan[0].isCompleted, true);
  assert.equal(updated1.lastModifiedAtIso, HOY);

  const mapAfter1 = buildDictamenReportStateMap(updated1, HOY);
  assert.equal(mapAfter1.managementPlan.progressLabel, '1/2 verificados');
});

test('SPEC-004 [RF-04.5]: markDictamenAsSavedLocally y buildBrixyContextFromDictamen sellan con hoy y trasladan contexto a Brixy IA', () => {
  const saved = markDictamenAsSavedLocally(SAMPLE_MILDIU_DICTAMEN, HOY);
  assert.equal(saved.isSavedLocally, true);
  assert.equal(saved.savedAtIso, HOY);

  const brixyContext = buildBrixyContextFromDictamen(saved, HOY);
  assert.equal(brixyContext.dictamenId, 'DIC-2026-0042');
  assert.equal(brixyContext.pathogenCommonName, 'Mildiu de la Vid');
  assert.equal(brixyContext.confidencePercent, 94);
  assert.equal(brixyContext.injectedAtIso, HOY);
});
