import 'foliar_dictamen_report.dart';

/// Funciones puras del Informe de Dictamen con "hoy" como parámetro explícito (SPEC-004).
class DictamenPureLogic {
  const DictamenPureLogic._();

  static Map<String, dynamic> formatDictamenTimestampForField(
    String analyzedAtIso,
    String hoy,
  ) {
    final dayHoy = hoy.substring(0, 10);
    final dayAnalyzed = analyzedAtIso.length >= 10
        ? analyzedAtIso.substring(0, 10)
        : dayHoy;
    final timePart = analyzedAtIso.length >= 16
        ? analyzedAtIso.substring(11, 16)
        : '09:42';
    final isFromToday = dayHoy == dayAnalyzed;

    return {
      'isFromToday': isFromToday,
      'formattedDateLabel':
          isFromToday ? 'Hoy, $timePart' : '$dayAnalyzed, $timePart',
    };
  }

  static FoliarDictamenReport toggleManagementPlanStep(
    FoliarDictamenReport report,
    String stepId,
    String hoy,
  ) {
    final updatedSteps = report.agronomicManagementPlan.map((step) {
      if (step.stepId == stepId) {
        return step.copyWith(isCompleted: !step.isCompleted);
      }
      return step;
    }).toList(growable: false);

    return report.copyWith(agronomicManagementPlan: updatedSteps);
  }

  static FoliarDictamenReport markDictamenAsSavedLocally(
    FoliarDictamenReport report,
    String hoy,
  ) {
    return report.copyWith(
      isSavedLocally: true,
      savedAtIso: hoy,
    );
  }

  static BrixyConsultationContext buildBrixyContextFromDictamen(
    FoliarDictamenReport report,
    String hoy,
  ) {
    final location = '${report.blockName} · ${report.lotName}';
    return BrixyConsultationContext(
      dictamenId: report.dictamenId,
      pathogenCommonName: report.pathogenCommonName,
      pathogenScientificName: report.pathogenScientificName,
      riskLevel: report.riskLevel,
      confidencePercent: report.confidencePercent,
      severityLevel: report.severityLevel,
      blockAndLotLabel: location,
      injectedAtIso: hoy,
      initialPromptText:
          'Analicé una hoja en $location con diagnóstico de ${report.pathogenCommonName} (${report.pathogenScientificName}, ${report.confidencePercent}% de confianza, severidad ${report.severityLevel}). ¿Qué tratamiento recomiendas?',
    );
  }

  static Map<String, dynamic> buildDictamenReportStateMap(
    FoliarDictamenReport report,
    String hoy,
  ) {
    final dateInfo =
        formatDictamenTimestampForField(report.analyzedAtIso, hoy);
    final completedCount = report.agronomicManagementPlan
        .where((s) => s.isCompleted)
        .length;
    final totalSteps = report.agronomicManagementPlan.length;

    return {
      'evaluatedAtIso': hoy,
      'dictamenId': report.dictamenId,
      'cacheWidthPx': 480,
      'riskBadgeLabel': report.riskBadgeLabel,
      'confidenceBadge': '${report.confidencePercent}% de confianza',
      'locationBadge': '${report.blockName} · ${report.lotName}',
      'dateTimeBadge': dateInfo['formattedDateLabel'],
      'commonName': report.pathogenCommonName,
      'scientificName': report.pathogenScientificName,
      'confidencePercent': report.confidencePercent,
      'severityLevel': report.severityLevel,
      'actionsCountBadge': '$totalSteps acciones',
      'progressLabel': '$completedCount/$totalSteps verificados',
      'isSavedLocally': report.isSavedLocally,
      'saveButtonLabel': report.isSavedLocally
          ? 'Guardado en Historial'
          : 'Guardar Dictamen',
    };
  }
}
