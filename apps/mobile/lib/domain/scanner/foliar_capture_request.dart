import 'camera_parameters.dart';

/// DTO de captura foliar ya comprimida (<= 800x800 px, <= 350 KB, Constitución Art. IV.2).
class FoliarCaptureRequest {
  const FoliarCaptureRequest({
    required this.captureId,
    required this.source,
    required this.compressedImagePath,
    required this.imageWidth,
    required this.imageHeight,
    required this.fileSizeBytes,
    required this.lightingCondition,
    required this.cameraParameters,
    required this.capturedAtIso,
  });

  final String captureId;
  final String source; // 'camera_shutter' | 'gallery_picker'
  final String compressedImagePath;
  final int imageWidth;
  final int imageHeight;
  final int fileSizeBytes;
  final String lightingCondition;
  final CameraParameters cameraParameters;
  final String capturedAtIso;
}
