import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../data/remote/cepal_cloud_connector.dart';
import '../../domain/dictamen/foliar_dictamen_report.dart';
import '../../domain/scanner/camera_parameters.dart';
import '../../domain/scanner/foliar_scanner_repository.dart';
import '../../domain/scanner/scanner_pure_logic.dart';

class FoliarScannerController extends ChangeNotifier {
  FoliarScannerController({
    required FoliarScannerRepository repository,
    this.onRedirectToDictamen,
    this.onNewAiDictamenCreated,
    String initialHoy = '2026-11-28T12:00:00-04:00',
  }) : _repository = repository,
       _hoy = initialHoy;

  static const MethodChannel _cameraChannel = MethodChannel(
    'cepal.vidsana/camera',
  );

  final FoliarScannerRepository _repository;
  final void Function(String dictamenId, String hoy)? onRedirectToDictamen;
  final void Function(FoliarDictamenReport report, String hoy)?
      onNewAiDictamenCreated;

  String _hoy;
  bool _isSensorActive = true;
  bool _isSettingsOpen = false;
  String _lightingCondition = 'optimal_light';
  String _analysisStage = 'idle';
  bool _isValidVineLeaf = true;
  String? _warningMessage;

  int? _cameraTextureId;
  int _sensorOrientation = 90;
  bool _isInitializingCamera = false;
  String? _capturedImageBase64;
  String? _liveStageMessage;

  CameraParameters _cameraParameters = const CameraParameters(
    flashMode: 'off',
    zoomLevel: 1.0,
    leafSide: 'upper_surface_haz',
    blockCode: 'Viñedo General',
    lotCode: 'Muestra Foliar',
  );

  bool get isSensorActive => _isSensorActive;
  bool get isSettingsOpen => _isSettingsOpen;
  String get analysisStage => _analysisStage;
  CameraParameters get cameraParameters => _cameraParameters;
  int? get cameraTextureId => _cameraTextureId;
  int get sensorOrientation => _sensorOrientation;
  String? get warningMessage => _warningMessage;
  String? get capturedImageBase64 => _capturedImageBase64;
  String? get liveStageMessage => _liveStageMessage;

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

  /// Inicializa la cámara nativa trasera de Android (`Camera2`) y vincula su SurfaceTexture.
  Future<void> initializeNativeCamera() async {
    if (!CepalCloudConnector.instance.isEnabled) return;
    if (_isInitializingCamera || _cameraTextureId != null) return;
    _isInitializingCamera = true;
    try {
      final res = await _cameraChannel.invokeMapMethod<String, dynamic>(
        'initCamera',
      );
      if (res != null && res['textureId'] != null) {
        _cameraTextureId = (res['textureId'] as num).toInt();
        _sensorOrientation =
            (res['sensorOrientation'] as num?)?.toInt() ?? 90;
        _isSensorActive = true;
        _warningMessage = null;
        notifyListeners();
      }
    } catch (_) {
      _warningMessage =
          'Toque "Escanear hoja" para activar la cámara o "Cargar foto" para subir desde Galería';
      notifyListeners();
    } finally {
      _isInitializingCamera = false;
    }
  }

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
      if (CepalCloudConnector.instance.isEnabled) {
        _cameraChannel.invokeMethod('setZoom', {'zoom': zoom});
      }
    }
  }

  void updateFlashMode(String flashMode, String hoy) {
    _hoy = hoy;
    if (ScannerPureLogic.validFlashModes.contains(flashMode)) {
      _cameraParameters = _cameraParameters.copyWith(flashMode: flashMode);
      notifyListeners();
      if (CepalCloudConnector.instance.isEnabled) {
        _cameraChannel.invokeMethod('setFlash', {'mode': flashMode});
      }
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

  void clearWarning() {
    _warningMessage = null;
    notifyListeners();
  }

  void triggerCaptureOrGallery({
    required String source,
    required String hoy,
  }) {
    if (_analysisStage != 'idle') return;
    _hoy = hoy;
    _isSettingsOpen = false;
    _warningMessage = null;

    // En dispositivo real (live integration activa), tanto Cámara como Galería usan hardware real y Cloud Run IA
    if (CepalCloudConnector.instance.isEnabled) {
      _runLiveHardwareCaptureAndAiAnalysis(source: source, hoy: hoy);
      return;
    }

    // Modo test de widgets (síncrono determinístico)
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

    _analysisStage = 'analyzing_model';
    notifyListeners();

    final dictamenId = _repository.analyzeFoliarSampleOffline(
      captureRequest,
      hoy,
    );

    _analysisStage = 'completed';
    _isValidVineLeaf = true;
    notifyListeners();

    onRedirectToDictamen?.call(dictamenId, hoy);
    _analysisStage = 'idle';
  }

  Future<void> _runLiveHardwareCaptureAndAiAnalysis({
    required String source,
    required String hoy,
  }) async {
    try {
      if (source != 'gallery_picker' && _cameraTextureId == null) {
        await initializeNativeCamera();
      }

      _analysisStage = 'compressing';
      _liveStageMessage = source == 'gallery_picker'
          ? 'Abriendo tus fotos...'
          : 'Preparando la foto de la hoja...';
      notifyListeners();

      final method = source == 'gallery_picker'
          ? 'pickFromGallery'
          : 'capturePhoto';
      final captureMap = await _cameraChannel
          .invokeMapMethod<String, dynamic>(method);

      if (captureMap == null || captureMap['base64'] == null) {
        // Usuario canceló la galería
        _analysisStage = 'idle';
        _liveStageMessage = null;
        _capturedImageBase64 = null;
        _isSensorActive = true;
        notifyListeners();
        return;
      }

      final imageBase64 = captureMap['base64'] as String;
      _capturedImageBase64 = imageBase64;
      _analysisStage = 'analyzing_model';
      _liveStageMessage =
          'Revisando el estado de la hoja y preparando tu recomendación...';
      notifyListeners();

      final outcome = await CepalCloudConnector.instance
          .analyzeLeafImageOnCloudRun(
            imageBase64: imageBase64,
            blockName: _cameraParameters.blockCode,
            lotName: _cameraParameters.lotCode,
            hoy: hoy,
          );

      if (!outcome.isApproved || outcome.report == null) {
        _analysisStage = 'idle';
        _liveStageMessage = null;
        _capturedImageBase64 = null;
        _isSensorActive = true;
        _isValidVineLeaf = false;
        _warningMessage =
            outcome.rejectionReason ??
            'No pudimos revisar la foto. Por favor toma una foto más clara de una hoja de vid.';
        notifyListeners();
        return;
      }

      _analysisStage = 'completed';
      _isValidVineLeaf = true;
      _warningMessage = null;
      _liveStageMessage = '¡Listo! Ya tenemos el diagnóstico de tu hoja.';
      notifyListeners();

      final report = outcome.report!;
      onNewAiDictamenCreated?.call(report, hoy);
      onRedirectToDictamen?.call(report.dictamenId, hoy);

      _analysisStage = 'idle';
      _liveStageMessage = null;
      _capturedImageBase64 = null;
      _isSensorActive = true;
      notifyListeners();
    } catch (e) {
      _analysisStage = 'idle';
      _liveStageMessage = null;
      _capturedImageBase64 = null;
      _isSensorActive = true;
      _warningMessage = 'Error al capturar o analizar imagen: $e';
      notifyListeners();
    }
  }
}
