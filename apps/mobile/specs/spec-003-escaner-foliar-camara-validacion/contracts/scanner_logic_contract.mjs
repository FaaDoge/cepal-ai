// Contrato Puro Ejecutable — SPEC-003 (HU-03: Escáner Foliar con Controles de Cámara, Galería y Validación Visual)

const VALID_ZOOMS = [1.0, 1.5, 2.0];
const VALID_FLASH = ['off', 'auto', 'torch'];

export function evaluateLightingAndViewportPills(lightingCondition, flashMode, isSensorActive, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const visorPillLabel = isSensorActive ? 'Visor Activo' : 'Visor en Pausa';

  let lightPillLabel = 'Luz Óptima';
  let frameColorHex = '#D4E990'; // VidSana Lime reticle
  if (lightingCondition === 'low_light' && flashMode !== 'torch') {
    lightPillLabel = 'Luz Baja · Activar Flash';
    frameColorHex = '#F5CF8A';
  } else if (lightingCondition === 'harsh_shadow_warning') {
    lightPillLabel = 'Evitar Sombras Duras';
    frameColorHex = '#F5CF8A';
  }

  return Object.freeze({
    visorPillLabel,
    lightPillLabel,
    frameColorHex,
    evaluatedAtIso: hoy
  });
}

export function enforceImageCompressionBudget(rawWidth, rawHeight, rawBytes, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const maxDimension = 800;
  const w = Math.max(1, Number(rawWidth ?? 800));
  const h = Math.max(1, Number(rawHeight ?? 800));
  const scale = Math.min(1, maxDimension / Math.max(w, h));
  const targetWidth = Math.round(w * scale);
  const targetHeight = Math.round(h * scale);
  const dateCompact = String(hoy).slice(0, 10).replaceAll('-', '');

  return Object.freeze({
    captureId: `CAP-${dateCompact}-001`,
    targetWidth,
    targetHeight,
    targetQualityJpeg: 80,
    maxAllowedBytes: 350000,
    estimatedCompressedBytes: Math.min(220000, Math.round(Number(rawBytes ?? 200000) * 0.15)),
    compressedAtIso: hoy
  });
}

export function computeAnalysisStageMap(stageKey, isVineLeafValid, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const stages = {
    idle: { progressPercent: 0, stageLabel: '' },
    compressing: {
      progressPercent: 30,
      stageLabel: 'Comprimiendo imagen foliar (máx. 800x800 px)...'
    },
    validating_leaf: {
      progressPercent: 60,
      stageLabel: 'Validando encuadre de hoja de vid...'
    },
    analyzing_model: {
      progressPercent: 90,
      stageLabel: 'Ejecutando análisis fitosanitario local sin conexión...'
    },
    completed: {
      progressPercent: 100,
      stageLabel: 'Análisis completado. Abriendo dictamen...'
    }
  };

  const info = stages[stageKey] ?? stages.idle;
  const isProcessing = stageKey !== 'idle';
  const shouldRedirectToHistoryDictamen =
    stageKey === 'completed' && Boolean(isVineLeafValid);

  return Object.freeze({
    stageKey,
    progressPercent: info.progressPercent,
    stageLabel: info.stageLabel,
    isShutterDisabled: isProcessing,
    shouldRedirectToHistoryDictamen,
    timestampIso: hoy
  });
}

export function cycleCameraParameter(currentParams, paramType, nextValue, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const next = { ...currentParams, updatedAtIso: hoy };

  if (paramType === 'zoom') {
    next.zoomLevel = VALID_ZOOMS.includes(Number(nextValue))
      ? Number(nextValue)
      : currentParams.zoomLevel;
  } else if (paramType === 'flash') {
    next.flashMode = VALID_FLASH.includes(String(nextValue))
      ? String(nextValue)
      : currentParams.flashMode;
  } else if (paramType === 'leafSide') {
    next.leafSide =
      nextValue === 'underside_enves' ? 'underside_enves' : 'upper_surface_haz';
  } else if (paramType === 'blockLot' && typeof nextValue === 'object' && nextValue) {
    next.blockCode = nextValue.blockCode ?? currentParams.blockCode;
    next.lotCode = nextValue.lotCode ?? currentParams.lotCode;
  }

  return Object.freeze(next);
}

export function buildFoliarScannerStateMap(
  sensorActive,
  lightingCondition,
  cameraParams,
  analysisStage,
  leafValidation,
  hoy
) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const pills = evaluateLightingAndViewportPills(
    lightingCondition,
    cameraParams.flashMode,
    sensorActive,
    hoy
  );
  const stage = computeAnalysisStageMap(
    analysisStage,
    leafValidation?.isValidVineLeaf ?? true,
    hoy
  );
  const isProcessing = analysisStage !== 'idle';

  return Object.freeze({
    evaluatedAtIso: hoy,
    viewport: Object.freeze({
      topPills: Object.freeze([pills.visorPillLabel, pills.lightPillLabel]),
      centerFrame: Object.freeze({
        label: 'Análisis Foliar',
        guideDistanceLabel: '15–20 cm',
        borderColorHex: pills.frameColorHex
      }),
      bottomReminderBanner: 'Enfoque únicamente hojas de vid'
    }),
    progressOverlay: Object.freeze({
      isVisible: isProcessing,
      progressPercent: stage.progressPercent,
      stageLabel: stage.stageLabel
    }),
    validationWarning: Object.freeze({
      hasWarning: !(leafValidation?.isValidVineLeaf ?? true),
      message: leafValidation?.warningMessage ?? null
    }),
    cameraParameters: Object.freeze({ ...cameraParams }),
    bottomControls: Object.freeze({
      leftGalleryButton: Object.freeze({
        label: 'Subir imagen de galería',
        vectorIconKey: 'lucide_image_vector',
        sizeDp: 64,
        bgColorHex: '#D4E990',
        fgColorHex: '#2F3B12',
        isEnabled: !isProcessing
      }),
      centerShutterButton: Object.freeze({
        label: 'Capturar hoja',
        vectorIconKey: 'lucide_camera_vector',
        sizeDp: 96,
        bgColorHex: '#902C4E',
        fgColorHex: '#FFFFFF',
        isEnabled: !isProcessing
      }),
      rightSettingsButton: Object.freeze({
        label: 'Configuración de cámara',
        vectorIconKey: 'lucide_sliders_vector',
        sizeDp: 64,
        bgColorHex: '#F6E1E8',
        fgColorHex: '#902C4E',
        isEnabled: !isProcessing,
        activeSummaryLabel: `${cameraParams.blockCode} - ${cameraParams.lotCode} · ${cameraParams.zoomLevel}x`
      })
    }),
    redirectToHistoryDictamen: stage.shouldRedirectToHistoryDictamen
  });
}
