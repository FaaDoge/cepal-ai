import '../../domain/scanner/camera_parameters.dart';
import '../../domain/scanner/foliar_capture_request.dart';
import '../../domain/scanner/foliar_scanner_repository.dart';
import '../../domain/scanner/scanner_pure_logic.dart';

class MockFoliarScannerRepository implements FoliarScannerRepository {
  String _lastGeneratedDictamenId = 'DIC-2026-0042';

  String get lastGeneratedDictamenId => _lastGeneratedDictamenId;

  @override
  FoliarCaptureRequest compressAndPrepareCapture({
    required String source,
    required int rawWidth,
    required int rawHeight,
    required int rawBytes,
    required String blockCode,
    required String lotCode,
    required String flashMode,
    required double zoomLevel,
    required String leafSide,
    required String hoy,
  }) {
    final budget = ScannerPureLogic.enforceImageCompressionBudget(
      rawWidth: rawWidth,
      rawHeight: rawHeight,
      rawBytes: rawBytes,
      hoy: hoy,
    );

    return FoliarCaptureRequest(
      captureId: budget['captureId'] as String,
      source: source,
      compressedImagePath: 'assets/mocks/leaf_mildiu_800x600.jpg',
      imageWidth: budget['targetWidth'] as int,
      imageHeight: budget['targetHeight'] as int,
      fileSizeBytes: budget['estimatedCompressedBytes'] as int,
      lightingCondition: 'optimal_light',
      cameraParameters: CameraParameters(
        flashMode: flashMode,
        zoomLevel: zoomLevel,
        leafSide: leafSide,
        blockCode: blockCode,
        lotCode: lotCode,
      ),
      capturedAtIso: hoy,
    );
  }

  @override
  String analyzeFoliarSampleOffline(FoliarCaptureRequest request, String hoy) {
    _lastGeneratedDictamenId = 'DIC-2026-0042';
    return _lastGeneratedDictamenId;
  }
}
