import 'disease_catalog_entry.dart';

/// Estado de diagnóstico offline y almacenamiento del Panel Lateral (HU-02).
class OfflineSystemStatus {
  const OfflineSystemStatus({
    required this.isFoliarModelReadyOffline,
    required this.foliarModelLabel,
    required this.foliarModelVersion,
    required this.brixyConnectionMode,
    required this.brixyConnectionLabel,
    required this.hasApiKeyConfigured,
    required this.maskedApiKeyPreview,
    required this.savedReportsCount,
    required this.tempCacheSizeBytes,
    required this.captureGuidelines,
    required this.diseaseCatalog,
  });

  final bool isFoliarModelReadyOffline;
  final String foliarModelLabel;
  final String foliarModelVersion;
  final String brixyConnectionMode;
  final String brixyConnectionLabel;
  final bool hasApiKeyConfigured;
  final String maskedApiKeyPreview;
  final int savedReportsCount;
  final int tempCacheSizeBytes;
  final List<CaptureGuideline> captureGuidelines;
  final List<DiseaseCatalogEntry> diseaseCatalog;

  OfflineSystemStatus copyWith({
    bool? isFoliarModelReadyOffline,
    String? foliarModelLabel,
    String? foliarModelVersion,
    String? brixyConnectionMode,
    String? brixyConnectionLabel,
    bool? hasApiKeyConfigured,
    String? maskedApiKeyPreview,
    int? savedReportsCount,
    int? tempCacheSizeBytes,
    List<CaptureGuideline>? captureGuidelines,
    List<DiseaseCatalogEntry>? diseaseCatalog,
  }) {
    return OfflineSystemStatus(
      isFoliarModelReadyOffline:
          isFoliarModelReadyOffline ?? this.isFoliarModelReadyOffline,
      foliarModelLabel: foliarModelLabel ?? this.foliarModelLabel,
      foliarModelVersion: foliarModelVersion ?? this.foliarModelVersion,
      brixyConnectionMode: brixyConnectionMode ?? this.brixyConnectionMode,
      brixyConnectionLabel: brixyConnectionLabel ?? this.brixyConnectionLabel,
      hasApiKeyConfigured: hasApiKeyConfigured ?? this.hasApiKeyConfigured,
      maskedApiKeyPreview: maskedApiKeyPreview ?? this.maskedApiKeyPreview,
      savedReportsCount: savedReportsCount ?? this.savedReportsCount,
      tempCacheSizeBytes: tempCacheSizeBytes ?? this.tempCacheSizeBytes,
      captureGuidelines: captureGuidelines ?? this.captureGuidelines,
      diseaseCatalog: diseaseCatalog ?? this.diseaseCatalog,
    );
  }
}
