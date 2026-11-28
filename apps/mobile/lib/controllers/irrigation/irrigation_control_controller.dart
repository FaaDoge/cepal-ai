import 'package:flutter/foundation.dart';
import '../../data/remote/cepal_cloud_connector.dart';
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
  String? _lastSyncFeedback;

  List<ParcelIrrigationUnit> get parcels => _parcels;
  String? get lastSyncFeedback => _lastSyncFeedback;

  IrrigationOverview get overview =>
      IrrigationPureLogic.computeIrrigationOverviewMetrics(_parcels, _hoy);

  void replaceParcelsFromBackend(List<ParcelIrrigationUnit> remoteParcels) {
    _parcels = List<ParcelIrrigationUnit>.from(remoteParcels);
    notifyListeners();
  }

  void toggleParcelShift(String parcelId, String hoy) {
    _hoy = hoy;
    _parcels = _repository.toggleParcelShift(parcelId, hoy);
    final updated = _parcels.firstWhere(
      (p) => p.parcelId == parcelId,
      orElse: () => _parcels.first,
    );
    _lastSyncFeedback =
        'Guardando cambios de "${updated.blockName}" (${updated.statusBadgeLabel})...';
    notifyListeners();

    if (CepalCloudConnector.instance.isEnabled) {
      CepalCloudConnector.instance.syncFullBatch(parcels: _parcels).then((ok) {
        _lastSyncFeedback = ok
            ? '✓ Turno actualizado: ${updated.blockName} (${updated.statusBadgeLabel})'
            : '✓ Guardado en el celular: ${updated.blockName} (${updated.statusBadgeLabel})';
        notifyListeners();
      });
    }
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
    _lastSyncFeedback =
        'Guardando riego de ${waterDepthMm.toStringAsFixed(1)} mm...';
    notifyListeners();

    if (CepalCloudConnector.instance.isEnabled) {
      CepalCloudConnector.instance.syncFullBatch(parcels: _parcels).then((ok) {
        _lastSyncFeedback = ok
            ? '✓ Riego de ${waterDepthMm.toStringAsFixed(1)} mm guardado en tu cuenta'
            : '✓ Riego de ${waterDepthMm.toStringAsFixed(1)} mm guardado en el celular';
        notifyListeners();
      });
    }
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
    _lastSyncFeedback =
        'Registrando nuevo turno en "$blockName"...';
    notifyListeners();

    if (CepalCloudConnector.instance.isEnabled) {
      CepalCloudConnector.instance.syncFullBatch(parcels: _parcels).then((ok) {
        _lastSyncFeedback = ok
            ? '✓ Nuevo turno "$blockName" (${waterDepthMm.toStringAsFixed(1)} mm) registrado'
            : '✓ Nuevo turno "$blockName" guardado en el celular';
        notifyListeners();
      });
    }
  }
}
