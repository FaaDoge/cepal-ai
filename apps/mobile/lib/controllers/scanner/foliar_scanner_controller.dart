import 'package:flutter/foundation.dart';
import '../../domain/scanner/camera_parameters.dart';
import '../../domain/scanner/foliar_scanner_repository.dart';
import '../../domain/scanner/scanner_pure_logic.dart';

class FoliarScannerController extends ChangeNotifier {
  FoliarScannerController({
    required FoliarScannerRepository repository,
    this.onRedirectToDictamen,
    String initialHoy = '2026-11-28T12:00:00-04:00',
  }) : _repository = repository,
       _hoy = initialHoy;

  final FoliarScannerRepository _repository;
  final void Function(String dictamenId, String hoy)? onRedirectToDictamen;

  String _hoy;
  bool _isSensorActive = true;
  bool _isSettingsOpen = false;
  String _lightingCondition = 'optimal_light';
  String _analysisStage = 'idle';
  bool _isValidVineLeaf = true;
  String? _warningMessage;

  CameraParameters _cameraParameters = const CameraParameters(
    flashMode: 'off',
    zoomLevel: 1.0,
    leafSide: 'upper_surface_haz',
    blockCode: 'Cuartel Norte',
    lotCode: 'Lote 4',
  );

  bool get isSensorActive => _isSensorActive;
  bool get isSettingsOpen => _isSettingsOpen;
  String get analysisStage => _analysisStage;
  CameraParameters get cameraParameters => _cameraParameters;

  Map<String, dynamic> get stateMap =>
      ScannerPureLogic.buildFoliarScannerStateMap(
        sensorActive: _isSensorActive,
        lightingCondition: _lightingCondition,
        cameraParams: _cameraParameters,
        analysisStage: _analysisStage,
        isValidVineLeaf: _isValidVineLeaf,
        warningMessage: _warningMessage,
        hoy: _hoy,
      );

  void pauseSensorStream() {
    if (_isSensorActive) {
      _isSensorActive = false;
      notifyListeners();
    }
  }

  void resumeSensorStream() {
    if (!_isSensorActive && _analysisStage == 'idle') {
      _isSensorActive = true;
      notifyListeners();
    }
  }

  void toggleSettingsPanel() {
    _isSettingsOpen = !_isSettingsOpen;
    notifyListeners();
  }

  void updateZoomLevel(double zoom, String hoy) {
    _hoy = hoy;
    if (ScannerPureLogic.validZooms.contains(zoom)) {
      _cameraParameters = _cameraParameters.copyWith(zoomLevel: zoom);
      notifyListeners();
    }
  }

  void updateFlashMode(String flashMode, String hoy) {
    _hoy = hoy;
    if (ScannerPureLogic.validFlashModes.contains(flashMode)) {
      _cameraParameters = _cameraParameters.copyWith(flashMode: flashMode);
      notifyListeners();
    }
  }

  void selectPlot(String blockCode, String lotCode, String hoy) {
    _hoy = hoy;
    _cameraParameters = _cameraParameters.copyWith(
      blockCode: blockCode,
      lotCode: lotCode,
    );
    _isSettingsOpen = false;
    notifyListeners();
  }

  void triggerCaptureOrGallery({
    required String source,
    required String hoy,
  }) {
    if (_analysisStage != 'idle') return;
    _hoy = hoy;
    _isSettingsOpen = false;

    // 1. Pausa inmediata del stream de cámara y compresión (Constitución Art. IV)
    _isSensorActive = false;
    _analysisStage = 'compressing';
    notifyListeners();

    final captureRequest = _repository.compressAndPrepareCapture(
      source: source,
      rawWidth: 4000,
      rawHeight: 3000,
      rawBytes: 6000000,
      blockCode: _cameraParameters.blockCode,
      lotCode: _cameraParameters.lotCode,
      flashMode: _cameraParameters.flashMode,
      zoomLevel: _cameraParameters.zoomLevel,
      leafSide: _cameraParameters.leafSide,
      hoy: hoy,
    );

    // 2. Validación y análisis local
    _analysisStage = 'analyzing_model';
    notifyListeners();

    final dictamenId = _repository.analyzeFoliarSampleOffline(
      captureRequest,
      hoy,
    );

    // 3. Completado y redirección a Historial (Dictamen HU-04)
    _analysisStage = 'completed';
    _isValidVineLeaf = true;
    notifyListeners();

    onRedirectToDictamen?.call(dictamenId, hoy);
    _analysisStage = 'idle';
  }
}
