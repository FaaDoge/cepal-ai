import 'parcel_irrigation_unit.dart';

abstract class IrrigationRepository {
  List<ParcelIrrigationUnit> getParcels();
  List<ParcelIrrigationUnit> toggleParcelShift(String parcelId, String hoy);
  List<ParcelIrrigationUnit> updateParcelParameters({
    required String parcelId,
    required double waterDepthMm,
    required String nextExecutionLabel,
    required String hoy,
  });
  List<ParcelIrrigationUnit> createNewShift({
    required String blockName,
    required String grapeVariety,
    required String lotSector,
    required double waterDepthMm,
    required String nextExecutionLabel,
    required String hoy,
  });
}
