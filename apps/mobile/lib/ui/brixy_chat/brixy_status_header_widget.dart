import 'package:flutter/material.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';

/// Cabecera de estado de Brixy IA pill-rounded fiel a `04-brixy-ia.html` de Stitch (HU-06).
class BrixyStatusHeaderWidget extends StatelessWidget {
  const BrixyStatusHeaderWidget({
    super.key,
    required this.assistantName,
    required this.availabilityLabel,
    required this.engineVersion,
    required this.isOnline,
  });

  final String assistantName;
  final String availabilityLabel;
  final String engineVersion;
  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final dotColor = isOnline
        ? CepalThemeTokens.success
        : CepalThemeTokens.warning;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: CepalThemeTokens.surfaceLight,
        borderRadius: CepalThemeTokens.pillRadius,
        border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 40.0,
                      height: 40.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: CepalThemeTokens.limeSubtle,
                        border: Border.all(color: CepalThemeTokens.lime),
                      ),
                      alignment: Alignment.center,
                      child: const CepalVectorIcon(
                        iconKey: 'lucide_bot_vector',
                        color: CepalThemeTokens.onLimeText,
                        size: 20.0,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 11.0,
                        height: 11.0,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dotColor,
                          border: Border.all(color: Colors.white, width: 2.0),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assistantName,
                        key: const Key('brixy_header_name'),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: CepalThemeTokens.onSurfaceLight,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 6.0,
                            height: 6.0,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: dotColor,
                            ),
                          ),
                          const SizedBox(width: 6.0),
                          Expanded(
                            child: Text(
                              availabilityLabel,
                              key: const Key('brixy_availability_label'),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w600,
                                color: CepalThemeTokens.onLimeText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 5.0,
            ),
            decoration: BoxDecoration(
              color: CepalThemeTokens.canvasLight,
              borderRadius: CepalThemeTokens.pillRadius,
              border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
            ),
            child: Text(
              engineVersion,
              key: const Key('brixy_engine_version_badge'),
              style: const TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.w600,
                color: CepalThemeTokens.onSurfaceSecondaryLight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
