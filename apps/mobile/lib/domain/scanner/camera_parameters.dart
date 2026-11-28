/// Parámetros de cámara y parcela para el Escáner Foliar (HU-03 / SPEC-003).
class CameraParameters {
  const CameraParameters({
    required this.flashMode,
    required this.zoomLevel,
    required this.leafSide,
    required this.blockCode,
    required this.lotCode,
  });

  final String flashMode; // 'off' | 'auto' | 'torch'
  final double zoomLevel; // 1.0 | 1.5 | 2.0
  final String leafSide; // 'upper_surface_haz' | 'underside_enves'
  final String blockCode;
  final String lotCode;

  String get plotSummary => '$blockCode - $lotCode';

  CameraParameters copyWith({
    String? flashMode,
    double? zoomLevel,
    String? leafSide,
    String? blockCode,
    String? lotCode,
  }) {
    return CameraParameters(
      flashMode: flashMode ?? this.flashMode,
      zoomLevel: zoomLevel ?? this.zoomLevel,
      leafSide: leafSide ?? this.leafSide,
      blockCode: blockCode ?? this.blockCode,
      lotCode: lotCode ?? this.lotCode,
    );
  }
}
