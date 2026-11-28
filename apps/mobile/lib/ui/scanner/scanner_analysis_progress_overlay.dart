import 'package:flutter/material.dart';
import '../theme/cepal_theme_tokens.dart';

/// Overlay ligero de progreso durante la compresión y análisis foliar (HU-03).
class ScannerAnalysisProgressOverlay extends StatelessWidget {
  const ScannerAnalysisProgressOverlay({
    super.key,
    required this.isVisible,
    required this.progressPercent,
    required this.stageLabel,
  });

  final bool isVisible;
  final int progressPercent;
  final String stageLabel;

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();

    return Container(
      key: const Key('scanner_progress_overlay'),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: CepalThemeTokens.surfaceLight,
        borderRadius: CepalThemeTokens.pillRadius,
        border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  stageLabel,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: CepalThemeTokens.onSurfaceLight,
                  ),
                ),
              ),
              Text(
                '$progressPercent%',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: CepalThemeTokens.berry,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          LinearProgressIndicator(
            value: (progressPercent.clamp(0, 100)) / 100.0,
            backgroundColor: CepalThemeTokens.surfaceSunkenLight,
            color: CepalThemeTokens.berry,
            minHeight: 8.0,
          ),
        ],
      ),
    );
  }
}
