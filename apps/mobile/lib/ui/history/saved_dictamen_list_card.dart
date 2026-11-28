import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../domain/history/saved_dictamen_summary.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';

/// Tarjeta de registro guardado en el historial mostrando la miniatura real de la foto capturada
/// y botón `Ver Dictamen` (HU-05).
class SavedDictamenListCard extends StatelessWidget {
  const SavedDictamenListCard({
    super.key,
    required this.summary,
    required this.onViewDictamen,
  });

  final SavedDictamenSummary summary;
  final VoidCallback onViewDictamen;

  Uint8List? _tryDecodeBase64Thumbnail(String path) {
    if (!path.startsWith('data:image')) return null;
    final idx = path.indexOf(',');
    if (idx == -1 || idx + 1 >= path.length) return null;
    try {
      return base64Decode(path.substring(idx + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHealthy = summary.riskLevel == 'sana';
    final isCritical = summary.riskLevel == 'critico';
    final thumbBytes = _tryDecodeBase64Thumbnail(summary.thumbnailPath);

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
      key: Key('history_card_${summary.dictamenId}'),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Vista previa de la hoja (64x64 dp) con imagen real si fue tomada con cámara/galería
              Container(
                width: 64.0,
                height: 64.0,
                decoration: BoxDecoration(
                  color: const Color(0xFF233927),
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(
                    color: CepalThemeTokens.outlineSubtleLight,
                  ),
                ),
                clipBehavior: Clip.hardEdge,
                alignment: Alignment.center,
                child: thumbBytes != null
                    ? Image.memory(
                        thumbBytes,
                        width: 64.0,
                        height: 64.0,
                        fit: BoxFit.cover,
                      )
                    : const CepalVectorIcon(
                        iconKey: 'lucide_grape_vector',
                        color: CepalThemeTokens.lime,
                        size: 26.0,
                      ),
              ),
              const SizedBox(width: 14.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            summary.blockAndLotLabel,
                            style: const TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.w700,
                              color: CepalThemeTokens.onSurfaceLight,
                            ),
                          ),
                        ),
                        Text(
                          summary.confidenceLabel,
                          style: const TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w700,
                            color: CepalThemeTokens.berry,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      summary.dateTimeLabel,
                      style: const TextStyle(
                        fontSize: 12.0,
                        color: CepalThemeTokens.onSurfaceTertiaryLight,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      summary.diagnosisLabel,
                      style: const TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                        color: CepalThemeTokens.berry,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          const Divider(
            height: 1.0,
            color: CepalThemeTokens.outlineSubtleLight,
          ),
          const SizedBox(height: 10.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 5.0,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: CepalThemeTokens.pillRadius,
                  border: Border.all(color: badgeBorder),
                ),
                child: Text(
                  summary.riskBadgeLabel,
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w700,
                    color: badgeFg,
                  ),
                ),
              ),
              SizedBox(
                height: 40.0,
                child: ElevatedButton(
                  key: Key('history_view_dictamen_btn_${summary.dictamenId}'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CepalThemeTokens.berry,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  ),
                  onPressed: onViewDictamen,
                  child: Text(
                    summary.actionButtonLabel,
                    style: const TextStyle(
                      fontSize: 13.0,
                      fontWeight: FontWeight.w700,
                    ),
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
