import test from 'node:test';
import assert from 'node:assert/strict';
import {
  evaluateLightingAndViewportPills,
  enforceImageCompressionBudget,
  computeAnalysisStageMap,
  cycleCameraParameter,
  buildFoliarScannerStateMap
} from './scanner_logic_contract.mjs';

const HOY = '2026-11-28T12:00:00-04:00';

test('SPEC-003 [RF-03.1]: evaluateLightingAndViewportPills y buildFoliarScannerStateMap generan Visor Activo, Luz Óptima y recordatorio foliar', () => {
  const pills = evaluateLightingAndViewportPills('optimal_light', 'off', true, HOY);
  assert.equal(pills.visorPillLabel, 'Visor Activo');
  assert.equal(pills.lightPillLabel, 'Luz Óptima');
  assert.equal(pills.frameColorHex, '#D4E990');

  const stateMap = buildFoliarScannerStateMap(
    true,
    'optimal_light',
    {
      flashMode: 'off',
      zoomLevel: 1.0,
      leafSide: 'upper_surface_haz',
      blockCode: 'Cuartel Norte',
      lotCode: 'Lote 4'
    },
    'idle',
    { isValidVineLeaf: true, warningMessage: null },
    HOY
  );

  assert.deepEqual(stateMap.viewport.topPills, ['Visor Activo', 'Luz Óptima']);
  assert.equal(stateMap.viewport.centerFrame.label, 'Análisis Foliar');
  assert.equal(stateMap.viewport.bottomReminderBanner, 'Enfoque únicamente hojas de vid');
  assert.equal(stateMap.bottomControls.leftGalleryButton.sizeDp, 64);
  assert.equal(stateMap.bottomControls.centerShutterButton.sizeDp, 96);
  assert.equal(stateMap.bottomControls.rightSettingsButton.sizeDp, 64);
});

test('SPEC-003 [RF-03.4]: enforceImageCompressionBudget limita imágenes RAW a máx 800x800 px y <= 350 KB con parámetro hoy', () => {
  const budget = enforceImageCompressionBudget(4000, 3000, 6200000, HOY);
  assert.equal(budget.targetWidth, 800);
  assert.equal(budget.targetHeight, 600);
  assert.equal(budget.targetQualityJpeg, 80);
  assert.equal(budget.maxAllowedBytes, 350000);
  assert.equal(budget.captureId.startsWith('CAP-20261128'), true);
  assert.equal(budget.compressedAtIso, HOY);
});

test('SPEC-003 [RF-03.3]: cycleCameraParameter valida flash, zoom (1.0x, 1.5x, 2.0x) y cuartel/lote', () => {
  const base = {
    flashMode: 'off',
    zoomLevel: 1.0,
    leafSide: 'upper_surface_haz',
    blockCode: 'Cuartel Norte',
    lotCode: 'Lote 4'
  };
  const zoomed = cycleCameraParameter(base, 'zoom', 1.5, HOY);
  assert.equal(zoomed.zoomLevel, 1.5);

  const invalidZoom = cycleCameraParameter(base, 'zoom', 8.0, HOY);
  assert.equal(invalidZoom.zoomLevel, 1.0);

  const torch = cycleCameraParameter(base, 'flash', 'torch', HOY);
  assert.equal(torch.flashMode, 'torch');
});

test('SPEC-003 [RF-03.4, RF-03.5]: computeAnalysisStageMap bloquea obturador durante progreso y redirige a Historial al 100%', () => {
  const compressing = computeAnalysisStageMap('compressing', true, HOY);
  assert.equal(compressing.progressPercent, 30);
  assert.equal(compressing.isShutterDisabled, true);
  assert.equal(compressing.shouldRedirectToHistoryDictamen, false);

  const completed = computeAnalysisStageMap('completed', true, HOY);
  assert.equal(completed.progressPercent, 100);
  assert.equal(completed.shouldRedirectToHistoryDictamen, true);
});
