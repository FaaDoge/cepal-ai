import '../../domain/irrigation/irrigation_pure_logic.dart';
import '../../domain/irrigation/irrigation_repository.dart';
import '../../domain/irrigation/parcel_irrigation_unit.dart';

class MockIrrigationRepository implements IrrigationRepository {
  MockIrrigationRepository({bool startEmpty = false}) {
    if (startEmpty) {
      _parcels = [];
    }
  }

  void replaceParcels(List<ParcelIrrigationUnit> parcels) {
    _parcels = List<ParcelIrrigationUnit>.from(parcels);
  }

  List<ParcelIrrigationUnit> _parcels = const [
    ParcelIrrigationUnit(
      parcelId: 'ZONE-1',
      blockName: 'Cuartel Norte',
      grapeVariety: 'Cabernet',
      lotSector: 'Sector A · Goteo tecnificado',
      status: 'activo',
      statusBadgeLabel: 'Activo',
      soilMoisturePercent: 68,
      waterDepthMm: 18.5,
      nextExecutionLabel: 'En curso',
      nextExecutionTimeOnly: '18:30',
    ),
    ParcelIrrigationUnit(
      parcelId: 'ZONE-2',
      blockName: 'Cuartel Sur',
      grapeVariety: 'Merlot',
      lotSector: 'Sector B · Microaspersión',
      status: 'programado',
      statusBadgeLabel: 'Programado',
      soilMoisturePercent: 54,
      waterDepthMm: 12.0,
      nextExecutionLabel: 'Hoy 18:30',
      nextExecutionTimeOnly: '18:30',
    ),
    ParcelIrrigationUnit(
      parcelId: 'ZONE-3',
      blockName: 'Parral Este',
      grapeVariety: 'Chardonnay',
      lotSector: 'Sector C · Goteo subterráneo',
      status: 'en_pausa',
      statusBadgeLabel: 'En pausa',
      soilMoisturePercent: 64,
      waterDepthMm: 0.0,
      nextExecutionLabel: 'Mañana 06:00',
      nextExecutionTimeOnly: '06:00',
    ),
  ];

  @override
  List<ParcelIrrigationUnit> getParcels() => _parcels;

  @override
  List<ParcelIrrigationUnit> toggleParcelShift(String parcelId, String hoy) {
    _parcels = _parcels.map((p) {
      if (p.parcelId == parcelId) {
        return IrrigationPureLogic.toggleParcelIrrigationStatus(p, hoy);
      }
      return p;
    }).toList(growable: false);
    return _parcels;
  }

  @override
  List<ParcelIrrigationUnit> updateParcelParameters({
    required String parcelId,
    required double waterDepthMm,
    required String nextExecutionLabel,
    required String hoy,
  }) {
    _parcels = _parcels.map((p) {
      if (p.parcelId == parcelId) {
        return IrrigationPureLogic.updateParcelIrrigationConfig(
          parcel: p,
          newWaterDepthMm: waterDepthMm,
          newNextExecutionLabel: nextExecutionLabel,
          hoy: hoy,
        );
      }
      return p;
    }).toList(growable: false);
    return _parcels;
  }

  @override
  List<ParcelIrrigationUnit> createNewShift({
    required String blockName,
    required String grapeVariety,
    required String lotSector,
    required double waterDepthMm,
    required String nextExecutionLabel,
    required String hoy,
  }) {
    _parcels = IrrigationPureLogic.registerNewIrrigationShift(
      existingParcels: _parcels,
      blockName: blockName,
      grapeVariety: grapeVariety,
      lotSector: lotSector,
      waterDepthMm: waterDepthMm,
      nextExecutionLabel: nextExecutionLabel,
      hoy: hoy,
    );
    return _parcels;
  }
}
