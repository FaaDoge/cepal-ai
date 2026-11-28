import 'package:flutter/material.dart';
import '../../domain/dictamen/foliar_dictamen_report.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';

/// Lista verificable de Plan de Manejo Agronómico fiel a Stitch (HU-04).
class VerifiableManagementPlanList extends StatelessWidget {
  const VerifiableManagementPlanList({
    super.key,
    required this.steps,
    required this.actionsCountBadge,
    required this.onToggleStep,
  });

  final List<AgronomicPlanStep> steps;
  final String actionsCountBadge;
  final ValueChanged<String> onToggleStep;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: CepalThemeTokens.surfaceLight,
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Plan de Manejo Agronómico',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w700,
                    color: CepalThemeTokens.onSurfaceLight,
                  ),
                ),
              ),
              const SizedBox(width: 8.0),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 4.0,
                ),
                decoration: const BoxDecoration(
                  color: CepalThemeTokens.lime,
                  borderRadius: CepalThemeTokens.pillRadius,
                ),
                child: Text(
                  actionsCountBadge,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: CepalThemeTokens.onLimeText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          ...steps.map((step) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: InkWell(
                key: Key('dictamen_plan_step_${step.stepId}'),
                borderRadius: BorderRadius.circular(16.0),
                onTap: () => onToggleStep(step.stepId),
                child: Container(
                  padding: const EdgeInsets.all(14.0),
                  decoration: BoxDecoration(
                    color: CepalThemeTokens.surfaceSunkenLight,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(
                      color: CepalThemeTokens.outlineSubtleLight,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22.0,
                        height: 22.0,
                        decoration: BoxDecoration(
                          color: step.isCompleted
                              ? CepalThemeTokens.berry
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6.0),
                          border: Border.all(
                            color: CepalThemeTokens.berry,
                            width: 2.0,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: step.isCompleted
                            ? const CepalVectorIcon(
                                iconKey: 'check',
                                size: 14.0,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      const SizedBox(width: 12.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step.title,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                decoration: step.isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: CepalThemeTokens.onSurfaceLight,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              step.instruction,
                              style: const TextStyle(
                                fontSize: 12.0,
                                color:
                                    CepalThemeTokens.onSurfaceSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
