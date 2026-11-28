/// Resumen inmutable de un registro guardado para tarjetas del Historial Local (HU-05).
class SavedDictamenSummary {
  const SavedDictamenSummary({
    required this.dictamenId,
    required this.thumbnailPath,
    required this.thumbnailCachePx,
    required this.blockAndLotLabel,
    required this.dateTimeLabel,
    required this.diagnosisLabel,
    required this.confidenceLabel,
    required this.riskLevel,
    required this.riskBadgeLabel,
    required this.actionButtonLabel,
  });

  final String dictamenId;
  final String thumbnailPath;
  final int thumbnailCachePx;
  final String blockAndLotLabel;
  final String dateTimeLabel;
  final String diagnosisLabel;
  final String confidenceLabel;
  final String riskLevel;
  final String riskBadgeLabel;
  final String actionButtonLabel;
}
