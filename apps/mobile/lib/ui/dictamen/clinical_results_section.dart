import 'package:flutter/material.dart';
import '../theme/cepal_theme_tokens.dart';

/// Resultados clínicos: Nombre común y científico del patógeno, Confianza IA y Severidad
/// fiel a `03-dictamen-diagnostico-fitosanitario.html` de Stitch (HU-04).
class ClinicalResultsSection extends StatelessWidget {
  const ClinicalResultsSection({
    super.key,
    required this.commonName,
    required this.scientificName,
    required this.confidencePercent,
    required this.severityLevel,
  });

  final String commonName;
  final String scientificName;
  final int confidencePercent;
  final String severityLevel;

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
            'DICTAMEN FITOSANITARIO',
            style: TextStyle(
              fontSize: 11.0,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: CepalThemeTokens.berry,
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            commonName,
            key: const Key('dictamen_common_name'),
            style: const TextStyle(
              fontSize: 22.0,
              fontWeight: FontWeight.w700,
              color: CepalThemeTokens.onSurfaceLight,
            ),
          ),
          Text(
            scientificName,
            key: const Key('dictamen_scientific_name'),
            style: const TextStyle(
              fontSize: 13.5,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w500,
              color: CepalThemeTokens.onSurfaceSecondaryLight,
            ),
          ),
          const SizedBox(height: 14.0),
          Row(
            children: [
              // Tarjeta Métrica 1: Confianza IA
              Expanded(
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
                        '$confidencePercent%',
                        style: const TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.w700,
                          color: CepalThemeTokens.onSurfaceLight,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      const Text(
                        'Confianza IA',
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w500,
                          color: CepalThemeTokens.onSurfaceSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12.0),
              // Tarjeta Métrica 2: Severidad
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: CepalThemeTokens.errorBg,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: CepalThemeTokens.errorBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        severityLevel,
                        style: const TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.w700,
                          color: CepalThemeTokens.error,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      const Text(
                        'Severidad',
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w600,
                          color: CepalThemeTokens.errorText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
