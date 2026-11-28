import test from 'node:test';
import assert from 'node:assert/strict';
import {
  SAMPLE_SAVED_RECORDS,
  HISTORY_FILTER_CATEGORIES,
  computeSanitaryDistribution,
  filterAndSortHistoryRecords,
  buildHistoryOverviewStateMap
} from './history_logic_contract.mjs';

const HOY = '2026-11-28T12:00:00-04:00';

test('SPEC-005 [RF-05.1]: computeSanitaryDistribution calcula conteo total y porcentajes exactos (Sana 25%, Alerta 50%, Crítico 25%) con parámetro hoy', () => {
  const dist = computeSanitaryDistribution(SAMPLE_SAVED_RECORDS, HOY);
  assert.equal(dist.totalSavedRecords, 4);
  assert.equal(dist.sanaCount, 1);
  assert.equal(dist.sanaPercent, 25);
  assert.equal(dist.alertaCount, 2);
  assert.equal(dist.alertaPercent, 50);
  assert.equal(dist.criticoCount, 1);
  assert.equal(dist.criticoPercent, 25);
  assert.equal(dist.computedAtIso, HOY);

  const emptyDist = computeSanitaryDistribution([], HOY);
  assert.equal(emptyDist.totalSavedRecords, 0);
  assert.equal(emptyDist.sanaPercent, 0);
});

test('SPEC-005 [RF-05.2, RF-05.3]: filterAndSortHistoryRecords soporta los 5 chips exactos y búsqueda por cuartel, lote o patógeno sin tildes', () => {
  assert.deepEqual(
    HISTORY_FILTER_CATEGORIES.map((c) => c.label),
    ['Todas', 'Mildiu', 'Oídio', 'Botrytis', 'Hoja Sana']
  );

  const onlyOidio = filterAndSortHistoryRecords(SAMPLE_SAVED_RECORDS, 'oidio', '', HOY);
  assert.equal(onlyOidio.length, 1);
  assert.equal(onlyOidio[0].diagnosisLabel, 'Oídio');

  const searchByLot = filterAndSortHistoryRecords(SAMPLE_SAVED_RECORDS, 'todas', 'lote 2', HOY);
  assert.equal(searchByLot.length, 1);
  assert.equal(searchByLot[0].blockAndLotLabel, 'Cuartel Sur - Lote 2');

  const searchByAccentInsensitive = filterAndSortHistoryRecords(
    SAMPLE_SAVED_RECORDS,
    'todas',
    'oidio',
    HOY
  );
  assert.equal(searchByAccentInsensitive.length, 1);
  assert.equal(searchByAccentInsensitive[0].dictamenId, 'DIC-2026-0041');
});

test('SPEC-005 [RF-05.4, RF-05.5]: buildHistoryOverviewStateMap asegura cacheWidthPx: 128, botón Ver Dictamen y modo DICTAMEN_DETAIL_VIEW al seleccionar', () => {
  const listMode = buildHistoryOverviewStateMap(SAMPLE_SAVED_RECORDS, 'todas', '', null, HOY);
  assert.equal(listMode.activeMode, 'HISTORY_LIST_VIEW');
  assert.equal(listMode.filteredCards.length, 4);
  assert.equal(listMode.filteredCards[0].thumbnailCachePx, 128);
  assert.equal(listMode.filteredCards[0].actionButtonLabel, 'Ver Dictamen');

  const detailMode = buildHistoryOverviewStateMap(
    SAMPLE_SAVED_RECORDS,
    'todas',
    '',
    'DIC-2026-0042',
    HOY
  );
  assert.equal(detailMode.activeMode, 'DICTAMEN_DETAIL_VIEW');
  assert.equal(detailMode.selectedDictamen.dictamenId, 'DIC-2026-0042');
});
