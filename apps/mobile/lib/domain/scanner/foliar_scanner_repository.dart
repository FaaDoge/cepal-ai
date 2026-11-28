import 'foliar_capture_request.dart';

abstract class FoliarScannerRepository {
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
  });

  String analyzeFoliarSampleOffline(FoliarCaptureRequest request, String hoy);
}
