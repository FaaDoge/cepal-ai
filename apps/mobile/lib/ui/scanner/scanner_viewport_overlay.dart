import 'package:flutter/material.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';

/// Visor de captura foliar fiel a `01-escaner-foliar.html` de Stitch (HU-03).
class ScannerViewportOverlay extends StatelessWidget {
  const ScannerViewportOverlay({
    super.key,
    required this.visorPillLabel,
    required this.lightPillLabel,
    required this.reminderBannerText,
  });

  final String visorPillLabel;
  final String lightPillLabel;
  final String reminderBannerText;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CepalThemeTokens.canvasDark,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
      ),
      child: Stack(
        children: [
          // Fondo simulado de hoja de vid en parral
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24.0),
              child: Container(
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

          // Etiquetas Superiores (Visor Activo | Luz Óptima)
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
                _ViewportStatusPill(
                  pillKey: const Key('scanner_light_pill'),
                  iconKey: 'sun_vector',
                  label: lightPillLabel,
                ),
              ],
            ),
          ),

          // Marco Circular y Retícula Foliar Centrada (Diseño exacto Stitch)
          Center(
            child: SizedBox(
              width: 240.0,
              height: 240.0,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 230.0,
                    height: 230.0,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: CepalThemeTokens.lime.withValues(alpha: 0.45),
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
                        color: CepalThemeTokens.canvasDark,
                        borderRadius: CepalThemeTokens.pillRadius,
                        border: Border.all(
                          color: CepalThemeTokens.lime.withValues(alpha: 0.40),
                        ),
                      ),
                      child: const Text(
                        'ANÁLISIS FOLIAR',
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
                    size: const Size(176.0, 176.0),
                    painter: const _FoliarReticleCornersPainter(),
                  ),
                ],
              ),
            ),
          ),

          // Recordatorio inferior: "Enfoque únicamente hojas de vid"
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
                  color: CepalThemeTokens.canvasDark,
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
        color: CepalThemeTokens.canvasDark,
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

    // Top-left
    canvas.drawLine(const Offset(0, c), Offset.zero, paint);
    canvas.drawLine(Offset.zero, const Offset(c, 0), paint);
    // Top-right
    canvas.drawLine(Offset(w - c, 0), Offset(w, 0), paint);
    canvas.drawLine(Offset(w, 0), Offset(w, c), paint);
    // Bottom-left
    canvas.drawLine(Offset(0, h - c), Offset(0, h), paint);
    canvas.drawLine(Offset(0, h), Offset(c, h), paint);
    // Bottom-right
    canvas.drawLine(Offset(w - c, h), Offset(w, h), paint);
    canvas.drawLine(Offset(w, h - c), Offset(w, h), paint);

    // Center point
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.5),
      4.0,
      Paint()..color = CepalThemeTokens.lime,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
