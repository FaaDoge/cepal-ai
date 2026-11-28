import 'offline_system_status.dart';

/// Funciones puras del Panel Lateral con "hoy" como parámetro explícito (SPEC-002).
class DrawerPureLogic {
  const DrawerPureLogic._();

  static Map<String, dynamic> computeCacheClearTransition(
    OfflineSystemStatus currentStatus,
    String hoy,
  ) {
    final bytes = currentStatus.tempCacheSizeBytes.clamp(0, 999999999);
    final mb = (bytes / 1048576.0).toStringAsFixed(1);

    return {
      'nextTempCacheSizeBytes': 0,
      'freedMegabytesLabel': '$mb MB liberados',
      'savedReportsCountPreserved': currentStatus.savedReportsCount,
      'clearedAtIso': hoy,
    };
  }

  static Map<String, dynamic> validateAndMaskApiKey(
    String rawInput,
    String hoy,
  ) {
    final trimmed = rawInput.trim();
    if (trimmed.length < 12) {
      return {
        'isValid': false,
        'maskedPreview': '',
        'updatedAtIso': hoy,
        'errorMessage': 'La clave de API debe tener al menos 12 caracteres.',
      };
    }
    final suffix = trimmed.substring(trimmed.length - 4);
    return {
      'isValid': true,
      'maskedPreview': '••••••••••••$suffix',
      'updatedAtIso': hoy,
      'errorMessage': null,
    };
  }

  static Map<String, dynamic> buildReferenceDrawerStateMap({
    required OfflineSystemStatus status,
    required bool isCatalogExpanded,
    required bool isApiSectionExpanded,
    required bool hasNetwork,
    required String hoy,
  }) {
    final catalogById = <String, Map<String, dynamic>>{};
    for (final entry in status.diseaseCatalog) {
      catalogById[entry.id] = {
        'id': entry.id,
        'commonName': entry.commonName,
        'scientificName': entry.scientificName,
        'riskLevel': entry.riskLevel,
        'severityBadgeLabel': entry.severityBadgeLabel,
        'symptoms': entry.keyVisualSymptoms,
        'leafSideFocus': entry.leafSideFocus,
      };
    }

    final tempMb = (status.tempCacheSizeBytes / 1048576.0).toStringAsFixed(1);
    final canClear = status.tempCacheSizeBytes > 0;

    return {
      'evaluatedAtIso': hoy,
      'isCatalogExpanded': isCatalogExpanded,
      'isApiSectionExpanded': isApiSectionExpanded,
      'catalogById': catalogById,
      'foliarModelStatusLabel':
          status.isFoliarModelReadyOffline ? 'Activo offline' : 'No cargado',
      'brixyStatusLabel': hasNetwork && status.hasApiKeyConfigured
          ? 'Online / Sync listo'
          : status.brixyConnectionLabel,
      'savedReportsCount': status.savedReportsCount,
      'savedReportsLabel': '${status.savedReportsCount} informes',
      'tempCacheSizeLabel': '$tempMb MB',
      'canClearTempCache': canClear,
    };
  }
}
