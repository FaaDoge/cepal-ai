import 'package:flutter/foundation.dart';
import '../../data/remote/cepal_cloud_connector.dart';
import '../../domain/dictamen/dictamen_pure_logic.dart';
import '../../domain/dictamen/foliar_dictamen_report.dart';
import '../../domain/dictamen/local_dictamen_repository.dart';

class DictamenReportController extends ChangeNotifier {
  DictamenReportController({
    required LocalDictamenRepository repository,
    String initialDictamenId = 'DIC-2026-0042',
    this.onConsultBrixyWithContext,
    this.onBackToHistoryList,
    String initialHoy = '2026-11-28T12:00:00-04:00',
  }) : _repository = repository,
       _hoy = initialHoy,
       _activeReport = repository.getDictamenById(initialDictamenId);

  final LocalDictamenRepository _repository;
  final void Function(BrixyConsultationContext context, String hoy)?
      onConsultBrixyWithContext;
  final VoidCallback? onBackToHistoryList;

  FoliarDictamenReport _activeReport;
  String _hoy;
  String? _toastMessage;

  FoliarDictamenReport get activeReport => _activeReport;
  String? get toastMessage => _toastMessage;

  Map<String, dynamic> get stateMap =>
      DictamenPureLogic.buildDictamenReportStateMap(_activeReport, _hoy);

  void loadDictamen(String dictamenId, String hoy) {
    _hoy = hoy;
    _activeReport = _repository.getDictamenById(dictamenId);
    _toastMessage = null;
    notifyListeners();
  }

  void togglePlanStep(String stepId, String hoy) {
    _hoy = hoy;
    _activeReport = _repository.updateChecklistStep(
      _activeReport.dictamenId,
      stepId,
      hoy,
    );
    notifyListeners();
  }

  void saveDictamenLocally(String hoy) {
    _hoy = hoy;
    _activeReport = _repository.saveDictamenLocally(_activeReport, hoy);
    _toastMessage = 'Dictamen guardado en historial local';
    notifyListeners();

    if (CepalCloudConnector.instance.isEnabled) {
      CepalCloudConnector.instance.syncFullBatch(dictamenes: [_activeReport]);
    }
  }

  void consultBrixy(String hoy) {
    _hoy = hoy;
    final contextPayload = DictamenPureLogic.buildBrixyContextFromDictamen(
      _activeReport,
      hoy,
    );
    onConsultBrixyWithContext?.call(contextPayload, hoy);
  }
}
