import 'package:flutter/material.dart';
import '../../domain/dictamen/foliar_dictamen_report.dart';
import '../theme/cepal_theme_tokens.dart';

/// Tarjetas de Agente Causal y Síntomas Observados fiel a Stitch (HU-04).
class CausalAgentAndSymptomsCards extends StatelessWidget {
  const CausalAgentAndSymptomsCards({
    super.key,
    required this.causalAgentDescription,
    required this.observedSymptoms,
  });

  final String causalAgentDescription;
  final List<ObservedSymptomItem> observedSymptoms;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Agente Causal y Síntomas Observados',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: CepalThemeTokens.onSurfaceLight,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            causalAgentDescription,
            style: const TextStyle(
              fontSize: 12.5,
              color: CepalThemeTokens.onSurfaceSecondaryLight,
            ),
          ),
          const SizedBox(height: 12.0),
          ...observedSymptoms.map((symptom) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: CepalThemeTokens.surfaceSunkenLight,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(
                    color: CepalThemeTokens.outlineSubtleLight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      symptom.title,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: CepalThemeTokens.onSurfaceLight,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      symptom.detail,
                      style: const TextStyle(
                        fontSize: 12.0,
                        color: CepalThemeTokens.onSurfaceSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
