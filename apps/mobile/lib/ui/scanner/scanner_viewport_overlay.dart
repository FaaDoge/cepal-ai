import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';

/// Visor de captura foliar a pantalla completa con streaming en vivo desde Camera2 (`Texture`),
/// previsualización de foto capturada y overlay animado de escaneo IA en tiempo real.
class ScannerViewportOverlay extends StatelessWidget {
  const ScannerViewportOverlay({
    super.key,
    required this.visorPillLabel,
    required this.lightPillLabel,
    required this.reminderBannerText,
    this.cameraTextureId,
    this.sensorOrientation = 90,
    this.blockAndLotBadge,
    this.isProcessing = false,
    this.processingStageLabel,
    this.capturedImageBase64,
  });

  final String visorPillLabel;
  final String lightPillLabel;
  final String reminderBannerText;
  final int? cameraTextureId;
  final int sensorOrientation;
  final String? blockAndLotBadge;
  final bool isProcessing;
  final String? processingStageLabel;
  final String? capturedImageBase64;

  Uint8List? _decodeCapturedPreview(String? b64) {
    if (b64 == null || !b64.startsWith('data:image')) return null;
    final idx = b64.indexOf(',');
    if (idx == -1 || idx + 1 >= b64.length) return null;
    try {
      return base64Decode(b64.substring(idx + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final previewBytes = _decodeCapturedPreview(capturedImageBase64);

    return Container(
      decoration: BoxDecoration(
        color: CepalThemeTokens.canvasDark,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Imagen congelada durante el escaneo o stream de cámara en vivo (9:16 vertical)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24.0),
              child: previewBytes != null
                  ? Image.memory(
                      previewBytes,
                      fit: BoxFit.cover,
                    )
                  : cameraTextureId != null
                  ? FittedBox(
                      fit: BoxFit.cover,
                      clipBehavior: Clip.hardEdge,
                      child: SizedBox(
                        width: 720.0,
                        height: 1280.0,
                        child: Texture(textureId: cameraTextureId!),
                      ),
                    )
                  : Container(
                      color: const Color(0xFF1B2E1E),
                      alignment: Alignment.center,
                      child: const CepalVectorIcon(
                        iconKey: 'lucide_grape_vector',
                        size: 72.0,
                        color: Color(0x44D4E990),
                      ),
                    ),
            ),
          ),

          // 2. Etiquetas Superiores (Visor Activo | Cuartel | Luz Óptima)
          Positioned(
            top: 14.0,
            left: 14.0,
            right: 14.0,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8.0,
              runSpacing: 6.0,
              children: [
                _ViewportStatusPill(
                  pillKey: const Key('scanner_visor_pill'),
                  iconKey: 'lucide_scan_vector',
                  label: visorPillLabel,
                ),
                if (blockAndLotBadge != null)
                  _ViewportStatusPill(
                    pillKey: const Key('scanner_plot_pill'),
                    iconKey: 'lucide_grape_vector',
                    label: blockAndLotBadge!,
                  ),
                _ViewportStatusPill(
                  pillKey: const Key('scanner_light_pill'),
                  iconKey: 'sun_vector',
                  label: lightPillLabel,
                ),
              ],
            ),
          ),

          // 3. Marco Circular y Retícula Foliar Centrada
          Center(
            child: SizedBox(
              width: 250.0,
              height: 250.0,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 240.0,
                    height: 240.0,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: CepalThemeTokens.lime.withValues(alpha: 0.65),
                        width: 2.0,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 3.0,
                      ),
                      decoration: BoxDecoration(
                        color: CepalThemeTokens.canvasDark.withValues(
                          alpha: 0.85,
                        ),
                        borderRadius: CepalThemeTokens.pillRadius,
                        border: Border.all(
                          color: CepalThemeTokens.lime.withValues(alpha: 0.50),
                        ),
                      ),
                      child: const Text(
                        'ENFOQUE LA HOJA AQUÍ',
                        style: TextStyle(
                          fontSize: 10.0,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: CepalThemeTokens.lime,
                        ),
                      ),
                    ),
                  ),
                  CustomPaint(
                    size: const Size(184.0, 184.0),
                    painter: const _FoliarReticleCornersPainter(),
                  ),
                ],
              ),
            ),
          ),

          // 4. Recordatorio inferior: "Enfoque únicamente hojas de vid"
          Positioned(
            bottom: 14.0,
            left: 14.0,
            right: 14.0,
            child: Center(
              child: Container(
                key: const Key('scanner_leaf_reminder_pill'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14.0,
                  vertical: 7.0,
                ),
                decoration: BoxDecoration(
                  color: CepalThemeTokens.canvasDark.withValues(alpha: 0.85),
                  borderRadius: CepalThemeTokens.pillRadius,
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CepalVectorIcon(
                      iconKey: 'lucide_grape_vector',
                      size: 14.0,
                      color: CepalThemeTokens.lime,
                    ),
                    const SizedBox(width: 6.0),
                    Flexible(
                      child: Text(
                        reminderBannerText,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 5. Overlay de espera / escaneo en vivo cuando se toma o carga una foto
          if (isProcessing)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24.0),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.72),
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 76.0,
                        height: 76.0,
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: CepalThemeTokens.berry.withValues(alpha: 0.9),
                          border: Border.all(
                            color: CepalThemeTokens.lime,
                            width: 2.5,
                          ),
                        ),
                        child: const CircularProgressIndicator(
                          strokeWidth: 3.5,
                          color: CepalThemeTokens.lime,
                        ),
                      ),
                      const SizedBox(height: 18.0),
                      const Text(
                        'REVISANDO TU HOJA DE VID',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: CepalThemeTokens.lime,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        processingStageLabel ??
                            'Un momento por favor, estamos revisando la hoja y preparando el tratamiento...',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16.0),
                      SizedBox(
                        width: 220.0,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: const LinearProgressIndicator(
                            minHeight: 6.0,
                            backgroundColor: Colors.white24,
                            color: CepalThemeTokens.lime,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ViewportStatusPill extends StatelessWidget {
  const _ViewportStatusPill({
    required this.pillKey,
    required this.iconKey,
    required this.label,
  });

  final Key pillKey;
  final String iconKey;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: pillKey,
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: CepalThemeTokens.canvasDark.withValues(alpha: 0.82),
        borderRadius: CepalThemeTokens.pillRadius,
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CepalVectorIcon(
            iconKey: iconKey,
            size: 14.0,
            color: CepalThemeTokens.lime,
          ),
          const SizedBox(width: 6.0),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.0,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _FoliarReticleCornersPainter extends CustomPainter {
  const _FoliarReticleCornersPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = CepalThemeTokens.lime
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    const c = 24.0;
    final w = size.width;
    final h = size.height;

    canvas.drawLine(const Offset(0, c), Offset.zero, paint);
    canvas.drawLine(Offset.zero, const Offset(c, 0), paint);
    canvas.drawLine(Offset(w - c, 0), Offset(w, 0), paint);
    canvas.drawLine(Offset(w, 0), Offset(w, c), paint);
    canvas.drawLine(Offset(0, h - c), Offset(0, h), paint);
    canvas.drawLine(Offset(0, h), Offset(c, h), paint);
    canvas.drawLine(Offset(w - c, h), Offset(w, h), paint);
    canvas.drawLine(Offset(w, h - c), Offset(w, h), paint);

    canvas.drawCircle(
      Offset(w * 0.5, h * 0.5),
      4.0,
      Paint()..color = CepalThemeTokens.lime,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
