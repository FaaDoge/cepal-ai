import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';

/// Cabecera con botón de retroceso e imagen real de la hoja capturada por cámara/galería
/// o ícono de respaldo si es un registro mock.
class DictamenHeaderImageCard extends StatelessWidget {
  const DictamenHeaderImageCard({
    super.key,
    required this.riskBadgeLabel,
    required this.confidenceBadge,
    required this.locationBadge,
    required this.dateTimeBadge,
    required this.onBack,
    this.imagePath,
  });

  final String riskBadgeLabel;
  final String confidenceBadge;
  final String locationBadge;
  final String dateTimeBadge;
  final VoidCallback onBack;
  final String? imagePath;

  Uint8List? _tryDecodeBase64Image(String? rawPath) {
    if (rawPath == null || !rawPath.startsWith('data:image')) return null;
    final commaIdx = rawPath.indexOf(',');
    if (commaIdx == -1 || commaIdx + 1 >= rawPath.length) return null;
    try {
      return base64Decode(rawPath.substring(commaIdx + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final memoryBytes = _tryDecodeBase64Image(imagePath);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SizedBox(
              width: 48.0,
              height: 48.0,
              child: IconButton(
                key: const Key('dictamen_back_btn'),
                onPressed: onBack,
                icon: const CepalVectorIcon(
                  iconKey: 'arrow_left',
                  color: CepalThemeTokens.onSurfaceLight,
                  size: 20.0,
                ),
              ),
            ),
            const SizedBox(width: 8.0),
            const Expanded(
              child: Text(
                'Informe de Dictamen',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  color: CepalThemeTokens.onSurfaceLight,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8.0),

        Container(
          height: 220.0,
          decoration: BoxDecoration(
            color: const Color(0xFF1F3322),
            borderRadius: BorderRadius.circular(20.0),
            border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (memoryBytes != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(20.0),
                  child: Image.memory(
                    memoryBytes,
                    fit: BoxFit.cover,
                  ),
                )
              else
                const Center(
                  child: CepalVectorIcon(
                    iconKey: 'lucide_grape_vector',
                    size: 64.0,
                    color: Color(0x66D4E990),
                  ),
                ),

              Positioned(
                top: 12.0,
                left: 12.0,
                right: 12.0,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8.0,
                  runSpacing: 6.0,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 5.0,
                      ),
                      decoration: BoxDecoration(
                        color: CepalThemeTokens.errorBg,
                        borderRadius: CepalThemeTokens.pillRadius,
                        border: Border.all(color: CepalThemeTokens.errorBorder),
                      ),
                      child: Text(
                        riskBadgeLabel,
                        key: const Key('dictamen_risk_badge'),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: CepalThemeTokens.error,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 5.0,
                      ),
                      decoration: BoxDecoration(
                        color: CepalThemeTokens.surfaceLight,
                        borderRadius: CepalThemeTokens.pillRadius,
                      ),
                      child: Text(
                        confidenceBadge,
                        key: const Key('dictamen_confidence_badge'),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: CepalThemeTokens.berry,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Positioned(
                bottom: 12.0,
                left: 12.0,
                right: 12.0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 6.0,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          locationBadge,
                          key: const Key('dictamen_location_badge'),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Text(
                        dateTimeBadge,
                        key: const Key('dictamen_datetime_badge'),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
