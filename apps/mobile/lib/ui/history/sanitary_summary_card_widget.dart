import 'package:flutter/material.dart';
import '../../domain/history/sanitary_distribution.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';

/// Tarjeta resumen de estado sanitario con barra segmentada (`Sana`, `Alerta`, `Crítico`)
/// fiel a `02-historial-local.html` de Stitch (HU-05).
class SanitarySummaryCardWidget extends StatelessWidget {
  const SanitarySummaryCardWidget({
    super.key,
    required this.distribution,
  });

  final SanitaryDistribution distribution;

  @override
  Widget build(BuildContext context) {
    final sanaFlex =
        distribution.sanaCount > 0 ? distribution.sanaCount : 0;
    final alertaFlex =
        distribution.alertaCount > 0 ? distribution.alertaCount : 0;
    final criticoFlex =
        distribution.criticoCount > 0 ? distribution.criticoCount : 0;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: CepalThemeTokens.surfaceLight,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 44.0,
                    height: 44.0,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: CepalThemeTokens.lime,
                    ),
                    alignment: Alignment.center,
                    child: const CepalVectorIcon(
                      iconKey: 'check',
                      color: CepalThemeTokens.onLimeText,
                      size: 22.0,
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Historial Local',
                        style: TextStyle(
                          fontSize: 17.0,
                          fontWeight: FontWeight.w700,
                          color: CepalThemeTokens.onSurfaceLight,
                        ),
                      ),
                      Text(
                        'Guardado en dispositivo • Sin conexión',
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w500,
                          color: CepalThemeTokens.onSurfaceTertiaryLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 6.0,
                ),
                decoration: BoxDecoration(
                  color: CepalThemeTokens.surfaceSunkenLight,
                  borderRadius: CepalThemeTokens.pillRadius,
                  border: Border.all(
                    color: CepalThemeTokens.outlineSubtleLight,
                  ),
                ),
                child: Text(
                  '${distribution.totalSavedRecords} registros',
                  key: const Key('history_total_records_badge'),
                  style: const TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w700,
                    color: CepalThemeTokens.berry,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14.0),
          // Barra segmentada de distribución porcentual
          ClipRRect(
            borderRadius: CepalThemeTokens.pillRadius,
            child: SizedBox(
              height: 10.0,
              child: distribution.totalSavedRecords == 0
                  ? Container(color: CepalThemeTokens.surfaceSunkenLight)
                  : Row(
                      children: [
                        if (sanaFlex > 0)
                          Expanded(
                            flex: sanaFlex,
                            child: Container(color: CepalThemeTokens.lime),
                          ),
                        if (alertaFlex > 0)
                          Expanded(
                            flex: alertaFlex,
                            child: Container(color: CepalThemeTokens.warning),
                          ),
                        if (criticoFlex > 0)
                          Expanded(
                            flex: criticoFlex,
                            child: Container(color: CepalThemeTokens.error),
                          ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 10.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SegmentLegend(
                dotColor: CepalThemeTokens.lime,
                label: 'Sana ${distribution.sanaPercent.toStringAsFixed(0)}%',
              ),
              _SegmentLegend(
                dotColor: CepalThemeTokens.warning,
                label:
                    'Alerta ${distribution.alertaPercent.toStringAsFixed(0)}%',
              ),
              _SegmentLegend(
                dotColor: CepalThemeTokens.error,
                label:
                    'Crítico ${distribution.criticoPercent.toStringAsFixed(0)}%',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SegmentLegend extends StatelessWidget {
  const _SegmentLegend({
    required this.dotColor,
    required this.label,
  });

  final Color dotColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10.0,
          height: 10.0,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dotColor,
          ),
        ),
        const SizedBox(width: 6.0),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: CepalThemeTokens.onSurfaceSecondaryLight,
          ),
        ),
      ],
    );
  }
}
