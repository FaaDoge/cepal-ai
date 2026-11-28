import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import '../../data/remote/cepal_cloud_connector.dart';
import '../../domain/drawer/drawer_pure_logic.dart';
import '../../domain/drawer/offline_system_status.dart';
import '../../domain/drawer/system_reference_repository.dart';

class ReferenceDrawerController extends ChangeNotifier {
  ReferenceDrawerController({
    required SystemReferenceRepository repository,
    String initialHoy = '2026-11-28T12:00:00-04:00',
  }) : _repository = repository,
       _hoy = initialHoy,
       _status = repository.getSystemStatus();

  final SystemReferenceRepository _repository;
  OfflineSystemStatus _status;
  bool _isCatalogExpanded = false;
  bool _isApiSectionExpanded = false;
  String? _lastFeedbackMessage;
  String? _apiKeyError;
  String _hoy;

  OfflineSystemStatus get status => _status;
  bool get isCatalogExpanded => _isCatalogExpanded;
  bool get isApiSectionExpanded => _isApiSectionExpanded;
  String? get lastFeedbackMessage => _lastFeedbackMessage;
  String? get apiKeyError => _apiKeyError;

  Map<String, dynamic> get stateMap =>
      DrawerPureLogic.buildReferenceDrawerStateMap(
        status: _status,
        isCatalogExpanded: _isCatalogExpanded,
        isApiSectionExpanded: _isApiSectionExpanded,
        hasNetwork: CepalCloudConnector.instance.isEnabled,
        hoy: _hoy,
      );

  void toggleCatalogExpanded() {
    _isCatalogExpanded = !_isCatalogExpanded;
    notifyListeners();
  }

  void toggleApiSectionExpanded() {
    _isApiSectionExpanded = !_isApiSectionExpanded;
    _apiKeyError = null;
    notifyListeners();
  }

  void clearTemporaryCache(String hoy) {
    _hoy = hoy;
    final transition = DrawerPureLogic.computeCacheClearTransition(
      _status,
      hoy,
    );
    _status = _repository.clearTemporaryCache(hoy);
    try {
      PaintingBinding.instance.imageCache.clear();
    } catch (_) {
      // Ignorado si PaintingBinding aún no está inicializado en tests unitarios puros
    }
    _lastFeedbackMessage =
        'Caché liberada (${transition['freedMegabytesLabel']})';
    notifyListeners();
  }

  bool saveApiKey(String rawKey, String hoy) {
    _hoy = hoy;
    final validation = DrawerPureLogic.validateAndMaskApiKey(rawKey, hoy);
    if (validation['isValid'] != true) {
      _apiKeyError = validation['errorMessage'] as String?;
      notifyListeners();
      return false;
    }
    _apiKeyError = null;
    _status = _repository.updateApiKeyConfig(
      validation['maskedPreview'] as String,
      hoy,
    );
    _lastFeedbackMessage = 'Clave de API actualizada';
    notifyListeners();
    return true;
  }
}
