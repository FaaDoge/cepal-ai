import 'package:flutter/foundation.dart';
import '../../domain/irrigation/irrigation_pure_logic.dart';
import '../../domain/irrigation/irrigation_repository.dart';
import '../../domain/irrigation/parcel_irrigation_unit.dart';

class IrrigationControlController extends ChangeNotifier {
  IrrigationControlController({
    required IrrigationRepository repository,
    String initialHoy = '2026-11-28T12:00:00-04:00',
  }) : _repository = repository,
       _hoy = initialHoy,
       _parcels = repository.getParcels();

  final IrrigationRepository _repository;
  List<ParcelIrrigationUnit> _parcels;
  String _hoy;

  List<ParcelIrrigationUnit> get parcels => _parcels;

  IrrigationOverview get overview =>
      IrrigationPureLogic.computeIrrigationOverviewMetrics(_parcels, _hoy);

  void toggleParcelShift(String parcelId, String hoy) {
    _hoy = hoy;
    _parcels = _repository.toggleParcelShift(parcelId, hoy);
    notifyListeners();
  }

  void configureParcel({
    required String parcelId,
    required double waterDepthMm,
    required String nextExecutionLabel,
    required String hoy,
  }) {
    _hoy = hoy;
    _parcels = _repository.updateParcelParameters(
      parcelId: parcelId,
      waterDepthMm: waterDepthMm,
      nextExecutionLabel: nextExecutionLabel,
      hoy: hoy,
    );
    notifyListeners();
  }

  void registerNewShift({
    required String blockName,
    required String grapeVariety,
    required String lotSector,
    required double waterDepthMm,
    required String nextExecutionLabel,
    required String hoy,
  }) {
    _hoy = hoy;
    _parcels = _repository.createNewShift(
      blockName: blockName,
      grapeVariety: grapeVariety,
      lotSector: lotSector,
      waterDepthMm: waterDepthMm,
      nextExecutionLabel: nextExecutionLabel,
      hoy: hoy,
    );
    notifyListeners();
  }
}
