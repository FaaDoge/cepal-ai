import '../dictamen/foliar_dictamen_report.dart';
import 'sanitary_distribution.dart';
import 'saved_dictamen_summary.dart';

/// Funciones puras del Historial Local con "hoy" como parámetro explícito (SPEC-005).
class HistoryPureLogic {
  const HistoryPureLogic._();

  static String normalizeSearchText(String input) {
    return input
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .trim();
  }

  static SanitaryDistribution computeSanitaryDistribution(
    List<FoliarDictamenReport> savedRecords,
    String hoy,
  ) {
    final total = savedRecords.length;
    if (total == 0) {
      return SanitaryDistribution(
        totalSavedRecords: 0,
        sanaCount: 0,
        sanaPercent: 0.0,
        alertaCount: 0,
        alertaPercent: 0.0,
        criticoCount: 0,
        criticoPercent: 0.0,
        computedAtIso: hoy,
      );
    }

    var sanaCount = 0;
    var alertaCount = 0;
    var criticoCount = 0;

    for (final r in savedRecords) {
      if (r.riskLevel == 'sana') {
        sanaCount++;
      } else if (r.riskLevel == 'alerta') {
        alertaCount++;
      } else if (r.riskLevel == 'critico') {
        criticoCount++;
      }
    }

    final sanaPct = double.parse(
      ((sanaCount * 100.0) / total).toStringAsFixed(1),
    );
    final alertaPct = double.parse(
      ((alertaCount * 100.0) / total).toStringAsFixed(1),
    );
    final criticoPct = double.parse(
      (100.0 - sanaPct - alertaPct).toStringAsFixed(1),
    );

    return SanitaryDistribution(
      totalSavedRecords: total,
      sanaCount: sanaCount,
      sanaPercent: sanaPct,
      alertaCount: alertaCount,
      alertaPercent: alertaPct,
      criticoCount: criticoCount,
      criticoPercent: criticoPct,
      computedAtIso: hoy,
    );
  }

  static List<SavedDictamenSummary> filterAndSortHistoryRecords({
    required List<FoliarDictamenReport> savedRecords,
    required HistoryFilterCategory categoryFilter,
    required String searchQuery,
    required String hoy,
  }) {
    final normalizedQuery = normalizeSearchText(searchQuery);
    final dayHoy = hoy.substring(0, 10);

    final sorted = [...savedRecords]..sort((a, b) {
      final aIsLive = a.dictamenId.startsWith('DIC-IA-');
      final bIsLive = b.dictamenId.startsWith('DIC-IA-');
      if (aIsLive && !bIsLive) return -1;
      if (!aIsLive && bIsLive) return 1;
      return b.analyzedAtIso.compareTo(a.analyzedAtIso);
    });

    final results = <SavedDictamenSummary>[];
    for (final rec in sorted) {
      final matchesCategory =
          categoryFilter == HistoryFilterCategory.todas ||
          rec.categoryKey == categoryFilter.key;

      final searchable = normalizeSearchText(
        '${rec.blockName} ${rec.lotName} ${rec.pathogenCommonName} ${rec.pathogenScientificName}',
      );
      final matchesQuery =
          normalizedQuery.isEmpty || searchable.contains(normalizedQuery);

      if (matchesCategory && matchesQuery) {
        final recDay = rec.analyzedAtIso.length >= 10
            ? rec.analyzedAtIso.substring(0, 10)
            : dayHoy;
        final recTime = rec.analyzedAtIso.length >= 16
            ? rec.analyzedAtIso.substring(11, 16)
            : '10:42';
        final dateTimeLabel =
            rec.dictamenId.startsWith('DIC-IA-')
            ? 'Recién escaneado (IA), $recTime'
            : recDay == dayHoy
            ? 'Hoy, $recTime'
            : '$recDay, $recTime';

        results.add(
          SavedDictamenSummary(
            dictamenId: rec.dictamenId,
            thumbnailPath: rec.imagePath,
            thumbnailCachePx: 128,
            blockAndLotLabel: '${rec.blockName} - ${rec.lotName}',
            dateTimeLabel: dateTimeLabel,
            diagnosisLabel: rec.pathogenCommonName,
            confidenceLabel: '${rec.confidencePercent}%',
            riskLevel: rec.riskLevel,
            riskBadgeLabel: rec.riskBadgeLabel,
            actionButtonLabel: 'Ver Dictamen',
          ),
        );
      }
    }
    return results;
  }
}
