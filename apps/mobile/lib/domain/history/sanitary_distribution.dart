/// Distribución porcentual sanitaria y categorías de filtro (HU-05 / SPEC-005).
enum HistoryFilterCategory {
  todas(key: 'todas', label: 'Todas'),
  mildiu(key: 'mildiu', label: 'Mildiu'),
  oidio(key: 'oidio', label: 'Oídio'),
  botrytis(key: 'botrytis', label: 'Botrytis'),
  hojaSana(key: 'hoja_sana', label: 'Hoja Sana');

  const HistoryFilterCategory({
    required this.key,
    required this.label,
  });

  final String key;
  final String label;
}

class SanitaryDistribution {
  const SanitaryDistribution({
    required this.totalSavedRecords,
    required this.sanaCount,
    required this.sanaPercent,
    required this.alertaCount,
    required this.alertaPercent,
    required this.criticoCount,
    required this.criticoPercent,
    required this.computedAtIso,
  });

  final int totalSavedRecords;
  final int sanaCount;
  final double sanaPercent;
  final int alertaCount;
  final double alertaPercent;
  final int criticoCount;
  final double criticoPercent;
  final String computedAtIso;
}
