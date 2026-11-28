/// Entidades del Catálogo de Enfermedades y Guía de Captura (HU-02 / SPEC-002).
class DiseaseCatalogEntry {
  const DiseaseCatalogEntry({
    required this.id,
    required this.commonName,
    required this.scientificName,
    required this.riskLevel,
    required this.severityBadgeLabel,
    required this.keyVisualSymptoms,
    required this.leafSideFocus,
  });

  final String id; // 'mildiu' | 'oidio' | 'botrytis' | 'healthy'
  final String commonName;
  final String scientificName;
  final String riskLevel; // 'healthy' | 'alert' | 'critical'
  final String severityBadgeLabel; // 'Alto' | 'Medio' | 'Crítico' | 'Óptimo'
  final List<String> keyVisualSymptoms;
  final String leafSideFocus;
}

class CaptureGuideline {
  const CaptureGuideline({
    required this.id,
    required this.title,
    required this.description,
    required this.vectorIconKey,
  });

  final String id;
  final String title;
  final String description;
  final String vectorIconKey;
}
