import 'package:flutter/material.dart';
import '../../controllers/dictamen/dictamen_report_controller.dart';
import 'causal_agent_and_symptoms_cards.dart';
import 'clinical_results_section.dart';
import 'dictamen_action_footer.dart';
import 'dictamen_header_image_card.dart';
import 'verifiable_management_plan_list.dart';

/// Vista completa del Informe de Dictamen Fitosanitario (HU-04 / SPEC-004).
class DictamenReportView extends StatelessWidget {
  const DictamenReportView({
    super.key,
    required this.controller,
    this.hoy = '2026-11-28T12:00:00-04:00',
  });

  final DictamenReportController controller;
  final String hoy;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final report = controller.activeReport;
        final stateMap = controller.stateMap;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              DictamenHeaderImageCard(
                riskBadgeLabel: stateMap['riskBadgeLabel'] as String,
                confidenceBadge: stateMap['confidenceBadge'] as String,
                locationBadge: stateMap['locationBadge'] as String,
                dateTimeBadge: stateMap['dateTimeBadge'] as String,
                imagePath: report.imagePath,
                onBack: () => controller.onBackToHistoryList?.call(),
              ),
              const SizedBox(height: 16.0),
              ClinicalResultsSection(
                commonName: report.pathogenCommonName,
                scientificName: report.pathogenScientificName,
                confidencePercent: report.confidencePercent,
                severityLevel: report.severityLevel,
              ),
              const SizedBox(height: 16.0),
              CausalAgentAndSymptomsCards(
                causalAgentDescription: report.causalAgentDescription,
                observedSymptoms: report.observedSymptoms,
              ),
              const SizedBox(height: 16.0),
              VerifiableManagementPlanList(
                steps: report.agronomicManagementPlan,
                actionsCountBadge: stateMap['actionsCountBadge'] as String,
                onToggleStep: (stepId) =>
                    controller.togglePlanStep(stepId, hoy),
              ),
              const SizedBox(height: 16.0),
              DictamenActionFooter(
                isSavedLocally: report.isSavedLocally,
                saveButtonLabel: stateMap['saveButtonLabel'] as String,
                onConsultBrixy: () => controller.consultBrixy(hoy),
                onSaveDictamen: () => controller.saveDictamenLocally(hoy),
              ),
              if (controller.toastMessage != null) ...[
                const SizedBox(height: 12.0),
                Center(
                  child: Text(
                    controller.toastMessage!,
                    key: const Key('dictamen_saved_toast'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
