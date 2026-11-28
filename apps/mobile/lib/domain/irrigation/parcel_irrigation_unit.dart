/// Entidades de parcelas y estado general de riego (HU-07 / SPEC-007).
class ParcelIrrigationUnit {
  const ParcelIrrigationUnit({
    required this.parcelId,
    required this.blockName,
    required this.grapeVariety,
    required this.lotSector,
    required this.status,
    required this.statusBadgeLabel,
    required this.soilMoisturePercent,
    required this.waterDepthMm,
    required this.nextExecutionLabel,
    this.nextExecutionTimeOnly = '18:30',
  });

  final String parcelId;
  final String blockName;
  final String grapeVariety;
  final String lotSector;
  final String status; // 'activo' | 'programado' | 'en_pausa'
  final String statusBadgeLabel; // 'Activo' | 'Programado' | 'En pausa'
  final int soilMoisturePercent;
  final double waterDepthMm;
  final String nextExecutionLabel;
  final String nextExecutionTimeOnly;

  String get headerTitle => '$blockName - $grapeVariety';

  ParcelIrrigationUnit copyWith({
    String? status,
    String? statusBadgeLabel,
    int? soilMoisturePercent,
    double? waterDepthMm,
    String? nextExecutionLabel,
  }) {
    return ParcelIrrigationUnit(
      parcelId: parcelId,
      blockName: blockName,
      grapeVariety: grapeVariety,
      lotSector: lotSector,
      status: status ?? this.status,
      statusBadgeLabel: statusBadgeLabel ?? this.statusBadgeLabel,
      soilMoisturePercent: soilMoisturePercent ?? this.soilMoisturePercent,
      waterDepthMm: waterDepthMm ?? this.waterDepthMm,
      nextExecutionLabel: nextExecutionLabel ?? this.nextExecutionLabel,
      nextExecutionTimeOnly: nextExecutionTimeOnly,
    );
  }
}

class IrrigationOverview {
  const IrrigationOverview({
    required this.activeZonesCount,
    required this.totalZonesCount,
    required this.averageSoilMoisturePercent,
    required this.nextScheduledShiftLabel,
    required this.evaluatedAtIso,
  });

  final int activeZonesCount;
  final int totalZonesCount;
  final int averageSoilMoisturePercent;
  final String nextScheduledShiftLabel;
  final String evaluatedAtIso;
}
