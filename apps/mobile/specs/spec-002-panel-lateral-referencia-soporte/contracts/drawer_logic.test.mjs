import test from 'node:test';
import assert from 'node:assert/strict';
import {
  DEFAULT_DISEASE_CATALOG,
  DEFAULT_CAPTURE_GUIDELINES,
  computeCacheClearTransition,
  evaluateOfflineReadinessStatus,
  validateAndMaskApiKey,
  buildReferenceDrawerStateMap
} from './drawer_logic_contract.mjs';

const HOY = '2026-11-28T12:00:00-04:00';

test('SPEC-002 [RF-02.1]: Catálogo Cepal contiene Mildiu, Oídio, Botrytis y Hoja Sana con semáforo VidSana y sin emojis', () => {
  assert.equal(DEFAULT_DISEASE_CATALOG.length, 4);
  assert.deepEqual(
    DEFAULT_DISEASE_CATALOG.map((item) => item.id),
    ['mildiu', 'oidio', 'botrytis', 'healthy']
  );

  const stateMap = buildReferenceDrawerStateMap(
    {
      foliarModelStatus: { isReadyOffline: true, label: 'Activo offline', modelVersion: 'v2.4' },
      brixyConnectionStatus: { mode: 'offline_fallback', label: 'Offline (Aislado)', hasApiKeyConfigured: true },
      savedReportsCount: 4,
      tempCacheSizeBytes: 4194304,
      captureGuidelines: DEFAULT_CAPTURE_GUIDELINES,
      diseaseCatalog: DEFAULT_DISEASE_CATALOG
    },
    true,
    false,
    false,
    HOY
  );

  assert.equal(stateMap.catalogOrderedIds.length, 4);
  assert.equal(stateMap.catalogById.mildiu.semaphore.badge, 'Alto');
  assert.equal(stateMap.catalogById.botrytis.semaphore.badge, 'Crítico');
  assert.equal(stateMap.catalogById.healthy.semaphore.badge, 'Óptimo');
  assert.equal(stateMap.catalogById.healthy.semaphore.bg, '#D4E990');
  assert.equal(stateMap.catalogById.healthy.semaphore.fg, '#2F3B12');
});

test('SPEC-002 [RF-02.2, RF-02.3]: computeCacheClearTransition libera caché temporal a 0 MB sin borrar informes guardados', () => {
  const current = {
    savedReportsCount: 4,
    tempCacheSizeBytes: 4194304 // 4.0 MB
  };

  const result = computeCacheClearTransition(current, HOY);
  assert.equal(result.nextTempCacheSizeBytes, 0);
  assert.equal(result.savedReportsCountPreserved, 4);
  assert.equal(result.freedMegabytesLabel, '4.0 MB liberados');
  assert.equal(result.clearedAtIso, HOY);
});

test('SPEC-002 [RF-02.4]: Guía de Captura en Campo incluye las 3 recomendaciones vectoriales', () => {
  assert.equal(DEFAULT_CAPTURE_GUIDELINES.length, 3);
  assert.deepEqual(
    DEFAULT_CAPTURE_GUIDELINES.map((g) => g.vectorIconKey),
    ['sun_optimal_light', 'frame_15_20_cm', 'leaf_underside_focus']
  );
});

test('SPEC-002 [RF-02.2, RF-02.5]: evaluateOfflineReadinessStatus y validateAndMaskApiKey funcionan con parámetro hoy', () => {
  const readiness = evaluateOfflineReadinessStatus(
    {
      foliarModelStatus: { isReadyOffline: true, modelVersion: 'v2.4' },
      brixyConnectionStatus: { hasApiKeyConfigured: true }
    },
    false,
    HOY
  );
  assert.equal(readiness.foliarModelBadge, 'Activo offline');
  assert.equal(readiness.canDiagnoseInField, true);
  assert.equal(readiness.lastCheckedAtIso, HOY);

  const invalidKey = validateAndMaskApiKey('corta', HOY);
  assert.equal(invalidKey.isValid, false);

  const validKey = validateAndMaskApiKey('AGRI-KEY-2026-CEPAL99', HOY);
  assert.equal(validKey.isValid, true);
  assert.equal(validKey.maskedPreview.endsWith('AL99'), true);
  assert.equal(validKey.maskedPreview.includes('AGRI-KEY'), false);
  assert.equal(validKey.updatedAtIso, HOY);
});
