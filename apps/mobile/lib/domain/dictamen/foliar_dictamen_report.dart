/// Entidades del Informe de Dictamen Fitosanitario (HU-04 / SPEC-004).
class ObservedSymptomItem {
  const ObservedSymptomItem({
    required this.title,
    required this.detail,
  });

  final String title;
  final String detail;
}

class AgronomicPlanStep {
  const AgronomicPlanStep({
    required this.stepId,
    required this.title,
    required this.instruction,
    required this.isCompleted,
  });

  final String stepId;
  final String title;
  final String instruction;
  final bool isCompleted;

  AgronomicPlanStep copyWith({bool? isCompleted}) {
    return AgronomicPlanStep(
      stepId: stepId,
      title: title,
      instruction: instruction,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class BrixyConsultationContext {
  const BrixyConsultationContext({
    required this.dictamenId,
    required this.pathogenCommonName,
    required this.pathogenScientificName,
    required this.riskLevel,
    required this.confidencePercent,
    required this.severityLevel,
    required this.blockAndLotLabel,
    required this.injectedAtIso,
    required this.initialPromptText,
  });

  final String dictamenId;
  final String pathogenCommonName;
  final String pathogenScientificName;
  final String riskLevel;
  final int confidencePercent;
  final String severityLevel;
  final String blockAndLotLabel;
  final String injectedAtIso;
  final String initialPromptText;
}

class FoliarDictamenReport {
  const FoliarDictamenReport({
    required this.dictamenId,
    required this.isSavedLocally,
    required this.imagePath,
    required this.riskLevel,
    required this.riskBadgeLabel,
    required this.confidencePercent,
    required this.severityLevel,
    required this.affectedFoliarAreaPercent,
    required this.blockName,
    required this.lotName,
    required this.analyzedAtIso,
    required this.pathogenCommonName,
    required this.pathogenScientificName,
    required this.categoryKey,
    required this.causalAgentDescription,
    required this.observedSymptoms,
    required this.agronomicManagementPlan,
    this.savedAtIso,
  });

  final String dictamenId;
  final bool isSavedLocally;
  final String imagePath;
  final String riskLevel; // 'sana' | 'alerta' | 'critico'
  final String riskBadgeLabel; // 'Óptimo' | 'Alerta' | 'Riesgo Alto' | 'Crítico'
  final int confidencePercent;
  final String severityLevel; // 'Nula' | 'Moderada' | 'Alta' | 'Crítica'
  final int affectedFoliarAreaPercent;
  final String blockName;
  final String lotName;
  final String analyzedAtIso;
  final String pathogenCommonName;
  final String pathogenScientificName;
  final String categoryKey; // 'mildiu' | 'oidio' | 'botrytis' | 'hoja_sana'
  final String causalAgentDescription;
  final List<ObservedSymptomItem> observedSymptoms;
  final List<AgronomicPlanStep> agronomicManagementPlan;
  final String? savedAtIso;

  FoliarDictamenReport copyWith({
    bool? isSavedLocally,
    List<AgronomicPlanStep>? agronomicManagementPlan,
    String? savedAtIso,
  }) {
    return FoliarDictamenReport(
      dictamenId: dictamenId,
      isSavedLocally: isSavedLocally ?? this.isSavedLocally,
      imagePath: imagePath,
      riskLevel: riskLevel,
      riskBadgeLabel: riskBadgeLabel,
      confidencePercent: confidencePercent,
      severityLevel: severityLevel,
      affectedFoliarAreaPercent: affectedFoliarAreaPercent,
      blockName: blockName,
      lotName: lotName,
      analyzedAtIso: analyzedAtIso,
      pathogenCommonName: pathogenCommonName,
      pathogenScientificName: pathogenScientificName,
      categoryKey: categoryKey,
      causalAgentDescription: causalAgentDescription,
      observedSymptoms: observedSymptoms,
      agronomicManagementPlan:
          agronomicManagementPlan ?? this.agronomicManagementPlan,
      savedAtIso: savedAtIso ?? this.savedAtIso,
    );
  }
}
