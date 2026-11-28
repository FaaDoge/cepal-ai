import 'camera_parameters.dart';

/// Funciones puras del Escáner Foliar con "hoy" como parámetro explícito (SPEC-003).
class ScannerPureLogic {
  const ScannerPureLogic._();

  static const List<double> validZooms = [1.0, 1.5, 2.0];
  static const List<String> validFlashModes = ['off', 'auto', 'torch'];

  static Map<String, dynamic> evaluateLightingAndViewportPills({
    required String lightingCondition,
    required String flashMode,
    required bool isSensorActive,
    required String hoy,
  }) {
    final visorPillLabel = isSensorActive ? 'Visor Activo' : 'Visor en Pausa';
    var lightPillLabel = 'Luz Óptima';
    var frameColorHex = '#D4E990';

    if (lightingCondition == 'low_light' && flashMode != 'torch') {
      lightPillLabel = 'Luz Baja · Activar Flash';
      frameColorHex = '#F5CF8A';
    } else if (lightingCondition == 'harsh_shadow_warning') {
      lightPillLabel = 'Evitar Sombras Duras';
      frameColorHex = '#F5CF8A';
    }

    return {
      'visorPillLabel': visorPillLabel,
      'lightPillLabel': lightPillLabel,
      'frameColorHex': frameColorHex,
      'evaluatedAtIso': hoy,
    };
  }

  static Map<String, dynamic> enforceImageCompressionBudget({
    required int rawWidth,
    required int rawHeight,
    required int rawBytes,
    required String hoy,
  }) {
    const maxDimension = 800;
    final w = rawWidth <= 0 ? 800 : rawWidth;
    final h = rawHeight <= 0 ? 800 : rawHeight;
    final largest = w > h ? w : h;
    final scale = largest > maxDimension ? maxDimension / largest : 1.0;
    final targetWidth = (w * scale).round();
    final targetHeight = (h * scale).round();
    final dateCompact = hoy.substring(0, 10).replaceAll('-', '');

    return {
      'captureId': 'CAP-$dateCompact-001',
      'targetWidth': targetWidth,
      'targetHeight': targetHeight,
      'targetQualityJpeg': 80,
      'maxAllowedBytes': 350000,
      'estimatedCompressedBytes':
          (rawBytes * 0.15).round().clamp(40000, 220000),
      'compressedAtIso': hoy,
    };
  }

  static Map<String, dynamic> computeAnalysisStageMap({
    required String stageKey,
    required bool isVineLeafValid,
    required String hoy,
  }) {
    int progressPercent = 0;
    String stageLabel = '';

    switch (stageKey) {
      case 'compressing':
        progressPercent = 30;
        stageLabel = 'Comprimiendo imagen foliar (máx. 800x800 px)...';
        break;
      case 'validating_leaf':
        progressPercent = 60;
        stageLabel = 'Validando encuadre de hoja de vid...';
        break;
      case 'analyzing_model':
        progressPercent = 90;
        stageLabel = 'Ejecutando análisis fitosanitario local sin conexión...';
        break;
      case 'completed':
        progressPercent = 100;
        stageLabel = 'Análisis completado. Abriendo dictamen...';
        break;
      default:
        progressPercent = 0;
        stageLabel = '';
    }

    final isProcessing = stageKey != 'idle';
    final shouldRedirect = stageKey == 'completed' && isVineLeafValid;

    return {
      'stageKey': stageKey,
      'progressPercent': progressPercent,
      'stageLabel': stageLabel,
      'isShutterDisabled': isProcessing,
      'shouldRedirectToHistoryDictamen': shouldRedirect,
      'timestampIso': hoy,
    };
  }

  static Map<String, dynamic> buildFoliarScannerStateMap({
    required bool sensorActive,
    required String lightingCondition,
    required CameraParameters cameraParams,
    required String analysisStage,
    required bool isValidVineLeaf,
    required String? warningMessage,
    required String hoy,
  }) {
    final pills = evaluateLightingAndViewportPills(
      lightingCondition: lightingCondition,
      flashMode: cameraParams.flashMode,
      isSensorActive: sensorActive,
      hoy: hoy,
    );
    final stage = computeAnalysisStageMap(
      stageKey: analysisStage,
      isVineLeafValid: isValidVineLeaf,
      hoy: hoy,
    );
    final isProcessing = analysisStage != 'idle';

    return {
      'evaluatedAtIso': hoy,
      'topPills': [pills['visorPillLabel'], pills['lightPillLabel']],
      'centerFrameLabel': 'Análisis Foliar',
      'bottomReminderBanner': 'Enfoque únicamente hojas de vid',
      'isProgressVisible': isProcessing,
      'progressPercent': stage['progressPercent'],
      'stageLabel': stage['stageLabel'],
      'hasValidationWarning': !isValidVineLeaf,
      'validationWarningMessage': warningMessage,
      'redirectToHistoryDictamen': stage['shouldRedirectToHistoryDictamen'],
    };
  }
}
