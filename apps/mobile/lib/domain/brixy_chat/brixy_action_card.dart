/// Tarjeta de acción agronómica estructurada en las respuestas de Brixy IA (HU-06 / SPEC-006).
class BrixyActionCard {
  const BrixyActionCard({
    required this.category,
    required this.title,
    required this.recommendation,
    required this.vectorIconKey,
  });

  final String category; // 'preventive_application' | 'canopy_management' | 'field_monitoring'
  final String title;
  final String recommendation;
  final String vectorIconKey;
}
