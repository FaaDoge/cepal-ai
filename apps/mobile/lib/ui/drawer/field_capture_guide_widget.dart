import 'package:flutter/material.dart';
import '../../domain/drawer/disease_catalog_entry.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';

/// Guía de Captura en Campo con 3 recomendaciones vectoriales (HU-02).
class FieldCaptureGuideWidget extends StatelessWidget {
  const FieldCaptureGuideWidget({
    super.key,
    required this.guidelines,
  });

  final List<CaptureGuideline> guidelines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0),
          child: Text(
            'GUÍA DE CAPTURA EN CAMPO',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: CepalThemeTokens.berry,
            ),
          ),
        ),
        const SizedBox(height: 8.0),
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: CepalThemeTokens.canvasLight,
            borderRadius: BorderRadius.circular(24.0),
            border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
          ),
          child: Column(
            children: guidelines.map((g) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  children: [
                    Container(
                      width: 32.0,
                      height: 32.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: CepalThemeTokens.lime.withValues(alpha: 0.45),
                        border: Border.all(color: CepalThemeTokens.limeHover),
                      ),
                      alignment: Alignment.center,
                      child: CepalVectorIcon(
                        iconKey: g.vectorIconKey == 'sun_optimal_light'
                            ? 'sun_vector'
                            : 'lucide_scan_vector',
                        size: 16.0,
                        color: CepalThemeTokens.onLimeText,
                      ),
                    ),
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Text(
                        g.title,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: CepalThemeTokens.onSurfaceLight,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(growable: false),
          ),
        ),
      ],
    );
  }
}
