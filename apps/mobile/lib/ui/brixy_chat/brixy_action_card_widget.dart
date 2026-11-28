import 'package:flutter/material.dart';
import '../../domain/brixy_chat/brixy_action_card.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';

/// Tarjeta de acción agronómica dentro de la burbuja de Brixy IA
/// fiel a `04-brixy-ia.html` de Stitch (HU-06).
class BrixyActionCardWidget extends StatelessWidget {
  const BrixyActionCardWidget({
    super.key,
    required this.card,
  });

  final BrixyActionCard card;

  @override
  Widget build(BuildContext context) {
    final isMonitoring = card.category == 'field_monitoring';
    final circleBg = isMonitoring
        ? CepalThemeTokens.warningBg
        : CepalThemeTokens.lime;
    final circleFg = isMonitoring
        ? CepalThemeTokens.warningText
        : CepalThemeTokens.onLimeText;

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: CepalThemeTokens.canvasLight,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32.0,
            height: 32.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: circleBg,
            ),
            alignment: Alignment.center,
            child: CepalVectorIcon(
              iconKey: 'lucide_grape_vector',
              color: circleFg,
              size: 16.0,
            ),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: CepalThemeTokens.onSurfaceLight,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  card.recommendation,
                  style: const TextStyle(
                    fontSize: 12.0,
                    color: CepalThemeTokens.onSurfaceSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
