import '../../domain/drawer/disease_catalog_entry.dart';
import '../../domain/drawer/drawer_pure_logic.dart';
import '../../domain/drawer/offline_system_status.dart';
import '../../domain/drawer/system_reference_repository.dart';

class MockSystemReferenceRepository implements SystemReferenceRepository {
  OfflineSystemStatus _status = const OfflineSystemStatus(
    isFoliarModelReadyOffline: true,
    foliarModelLabel: 'Activo offline',
    foliarModelVersion: 'v2.4',
    brixyConnectionMode: 'offline_fallback',
    brixyConnectionLabel: 'Offline (Aislado)',
    hasApiKeyConfigured: true,
    maskedApiKeyPreview: '••••••••••••99A1',
    savedReportsCount: 4,
    tempCacheSizeBytes: 4194304, // 4.0 MB
    captureGuidelines: [
      CaptureGuideline(
        id: 'guide-light',
        title: 'Iluminación óptima y sin sombras duras',
        description:
            'Evita sombras marcadas interponiendo tu cuerpo contra el sol rasante.',
        vectorIconKey: 'sun_optimal_light',
      ),
      CaptureGuideline(
        id: 'guide-frame',
        title: 'Encuadre foliar centrado a 15-20 cm',
        description:
            'Sitúa la cámara a 15-20 cm en paralelo a la superficie del haz foliar.',
        vectorIconKey: 'frame_15_20_cm',
      ),
      CaptureGuideline(
        id: 'guide-focus',
        title: 'Enfoque nítido y revisión del reverso de la hoja',
        description:
            'Sujeta el peciolo sin tapar la lámina y revisa el envés ante sospecha de Mildiu.',
        vectorIconKey: 'leaf_underside_focus',
      ),
    ],
    diseaseCatalog: [
      DiseaseCatalogEntry(
        id: 'mildiu',
        commonName: 'Mildiu',
        scientificName: 'Plasmopara viticola',
        riskLevel: 'alert',
        severityBadgeLabel: 'Alto',
        keyVisualSymptoms: [
          'Manchas aceitosas translúcidas en el haz y vello blanquecino en el envés en periodos húmedos.',
        ],
        leafSideFocus: 'Haz y envés foliar',
      ),
      DiseaseCatalogEntry(
        id: 'oidio',
        commonName: 'Oídio',
        scientificName: 'Uncinula necator',
        riskLevel: 'alert',
        severityBadgeLabel: 'Medio',
        keyVisualSymptoms: [
          'Polvillo gris ceniciento sobre hojas tiernas, enrollamiento en bordes y detención del crecimiento.',
        ],
        leafSideFocus: 'Haz, brotes y racimos',
      ),
      DiseaseCatalogEntry(
        id: 'botrytis',
        commonName: 'Podredumbre Gris / Botrytis',
        scientificName: 'Botrytis cinerea',
        riskLevel: 'critical',
        severityBadgeLabel: 'Crítico',
        keyVisualSymptoms: [
          'Necrosis marginal pardo-rojiza con deshidratación y pelusa aterciopelada gris en alta humedad.',
        ],
        leafSideFocus: 'Bordes foliares y racimos',
      ),
      DiseaseCatalogEntry(
        id: 'healthy',
        commonName: 'Hoja Sana',
        scientificName: 'Vitis vinifera',
        riskLevel: 'healthy',
        severityBadgeLabel: 'Óptimo',
        keyVisualSymptoms: [
          'Limbo verde uniforme, turgencia equilibrada, nervaduras sanas y ausencia de micelio o clorosis.',
        ],
        leafSideFocus: 'Superficie foliar completa',
      ),
    ],
  );

  @override
  OfflineSystemStatus getSystemStatus() => _status;

  @override
  OfflineSystemStatus clearTemporaryCache(String hoy) {
    final transition =
        DrawerPureLogic.computeCacheClearTransition(_status, hoy);
    _status = _status.copyWith(
      tempCacheSizeBytes: transition['nextTempCacheSizeBytes'] as int,
      savedReportsCount: transition['savedReportsCountPreserved'] as int,
    );
    return _status;
  }

  @override
  OfflineSystemStatus updateApiKeyConfig(String maskedPreview, String hoy) {
    _status = _status.copyWith(
      hasApiKeyConfigured: true,
      maskedApiKeyPreview: maskedPreview,
      brixyConnectionLabel: 'Online / Sync listo',
    );
    return _status;
  }
}
