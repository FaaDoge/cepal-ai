import 'parcel_irrigation_unit.dart';

/// Funciones puras del Control de Turnos de Riego con "hoy" como parámetro explícito (SPEC-007).
class IrrigationPureLogic {
  const IrrigationPureLogic._();

  static IrrigationOverview computeIrrigationOverviewMetrics(
    List<ParcelIrrigationUnit> parcelsList,
    String hoy,
  ) {
    final total = parcelsList.length;
    var activeCount = 0;
    var moistureSum = 0;
    var nextSchedule = '18:30';

    for (final p in parcelsList) {
      if (p.status == 'activo') activeCount++;
      moistureSum += p.soilMoisturePercent;
      if (p.status == 'programado') {
        nextSchedule = p.nextExecutionTimeOnly;
      }
    }

    final avgMoisture = total > 0 ? (moistureSum / total).round() : 0;

    return IrrigationOverview(
      activeZonesCount: activeCount,
      totalZonesCount: total,
      averageSoilMoisturePercent: avgMoisture,
      nextScheduledShiftLabel: nextSchedule,
      evaluatedAtIso: hoy,
    );
  }

  static ParcelIrrigationUnit toggleParcelIrrigationStatus(
    ParcelIrrigationUnit parcel,
    String hoy,
  ) {
    final isCurrentlyActive = parcel.status == 'activo';
    return parcel.copyWith(
      status: isCurrentlyActive ? 'en_pausa' : 'activo',
      statusBadgeLabel: isCurrentlyActive ? 'En pausa' : 'Activo',
      nextExecutionLabel: isCurrentlyActive ? 'En pausa' : 'En curso',
    );
  }

  static ParcelIrrigationUnit updateParcelIrrigationConfig({
    required ParcelIrrigationUnit parcel,
    required double newWaterDepthMm,
    required String newNextExecutionLabel,
    required String hoy,
  }) {
    final safeDepth = newWaterDepthMm.clamp(0.0, 100.0);
    return parcel.copyWith(
      waterDepthMm: safeDepth,
      nextExecutionLabel: newNextExecutionLabel,
    );
  }

  static List<ParcelIrrigationUnit> registerNewIrrigationShift({
    required List<ParcelIrrigationUnit> existingParcels,
    required String blockName,
    required String grapeVariety,
    required String lotSector,
    required double waterDepthMm,
    required String nextExecutionLabel,
    required String hoy,
  }) {
    final newUnit = ParcelIrrigationUnit(
      parcelId: 'ZONE-${existingParcels.length + 1}',
      blockName: blockName,
      grapeVariety: grapeVariety,
      lotSector: lotSector,
      status: 'programado',
      statusBadgeLabel: 'Programado',
      soilMoisturePercent: 60,
      waterDepthMm: waterDepthMm,
      nextExecutionLabel: nextExecutionLabel,
      nextExecutionTimeOnly: '18:30',
    );
    return [...existingParcels, newUnit];
  }
}
