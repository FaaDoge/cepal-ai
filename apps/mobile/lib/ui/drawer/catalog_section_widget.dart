import 'package:flutter/material.dart';
import '../../domain/drawer/disease_catalog_entry.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';

/// Acordeón de Catálogo de Enfermedades fiel al Drawer de Stitch (HU-02).
class CatalogSectionWidget extends StatelessWidget {
  const CatalogSectionWidget({
    super.key,
    required this.entries,
    required this.isExpanded,
    required this.onToggleExpand,
  });

  final List<DiseaseCatalogEntry> entries;
  final bool isExpanded;
  final VoidCallback onToggleExpand;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CepalThemeTokens.canvasLight,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
      ),
      padding: const EdgeInsets.all(14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: const Key('drawer_catalog_toggle_btn'),
            onTap: onToggleExpand,
            borderRadius: BorderRadius.circular(16.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 34.0,
                          height: 34.0,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: CepalThemeTokens.berry.withValues(alpha: 0.10),
                          ),
                          alignment: Alignment.center,
                          child: const CepalVectorIcon(
                            iconKey: 'lucide_grape_vector',
                            color: CepalThemeTokens.berry,
                            size: 16.0,
                          ),
                        ),
                        const SizedBox(width: 10.0),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Catálogo de Enfermedades',
                                style: TextStyle(
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.w700,
                                  color: CepalThemeTokens.berry,
                                ),
                              ),
                              Text(
                                'Patologías de viñedo',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: CepalThemeTokens.onSurfaceTertiaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10.0,
                      vertical: 4.0,
                    ),
                    decoration: BoxDecoration(
                      color: CepalThemeTokens.lime,
                      borderRadius: CepalThemeTokens.pillRadius,
                      border: Border.all(color: CepalThemeTokens.limeHover),
                    ),
                    child: Text(
                      '${entries.length} patologías',
                      style: const TextStyle(
                        fontSize: 11.0,
                        fontWeight: FontWeight.w700,
                        color: CepalThemeTokens.onLimeText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(height: 12.0),
            const Divider(
              height: 1.0,
              color: CepalThemeTokens.outlineSubtleLight,
            ),
            const SizedBox(height: 12.0),
            ...entries.map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: _CatalogDiseaseCard(entry: entry),
                )),
          ],
        ],
      ),
    );
  }
}

class _CatalogDiseaseCard extends StatelessWidget {
  const _CatalogDiseaseCard({required this.entry});

  final DiseaseCatalogEntry entry;

  @override
  Widget build(BuildContext context) {
    final isHealthy = entry.riskLevel == 'healthy';
    final isCritical = entry.riskLevel == 'critical';

    final badgeBg = isHealthy
        ? CepalThemeTokens.lime
        : isCritical
            ? CepalThemeTokens.errorBg
            : CepalThemeTokens.warningBg;
    final badgeFg = isHealthy
        ? CepalThemeTokens.onLimeText
        : isCritical
            ? CepalThemeTokens.errorText
            : CepalThemeTokens.warningText;
    final badgeBorder = isHealthy
        ? CepalThemeTokens.limeHover
        : isCritical
            ? CepalThemeTokens.errorBorder
            : CepalThemeTokens.warningBorder;

    return Container(
      key: Key('catalog_card_${entry.id}'),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: CepalThemeTokens.surfaceLight,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.commonName,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: CepalThemeTokens.onSurfaceLight,
                      ),
                    ),
                    Text(
                      entry.scientificName,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontStyle: FontStyle.italic,
                        color: CepalThemeTokens.onSurfaceTertiaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 4.0,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: CepalThemeTokens.pillRadius,
                  border: Border.all(color: badgeBorder),
                ),
                child: Text(
                  entry.severityBadgeLabel,
                  style: TextStyle(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w700,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Text(
            'Síntomas: ${entry.keyVisualSymptoms.join(' ')}',
            style: const TextStyle(
              fontSize: 12.0,
              color: CepalThemeTokens.onSurfaceSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}
