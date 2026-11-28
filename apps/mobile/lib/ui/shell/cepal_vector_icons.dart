import 'package:flutter/material.dart';

/// Iconografía vectorial lineal estilo Lucide sin emojis (Constitución & design.md).
class CepalVectorIcon extends StatelessWidget {
  const CepalVectorIcon({
    super.key,
    required this.iconKey,
    this.size = 20.0,
    this.color,
    this.strokeWidth = 2.0,
  });

  final String iconKey;
  final double size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? IconTheme.of(context).color ?? const Color(0xFF1F1A18);
    return CustomPaint(
      size: Size.square(size),
      painter: _LucideLineVectorPainter(
        iconKey: iconKey,
        color: effectiveColor,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _LucideLineVectorPainter extends CustomPainter {
  const _LucideLineVectorPainter({
    required this.iconKey,
    required this.color,
    required this.strokeWidth,
  });

  final String iconKey;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    switch (iconKey) {
      case 'lucide_menu_vector':
      case 'menu':
        canvas.drawLine(Offset(w * 0.16, h * 0.28), Offset(w * 0.84, h * 0.28), paint);
        canvas.drawLine(Offset(w * 0.16, h * 0.50), Offset(w * 0.84, h * 0.50), paint);
        canvas.drawLine(Offset(w * 0.16, h * 0.72), Offset(w * 0.84, h * 0.72), paint);
        break;
      case 'lucide_grape_vector':
      case 'grape':
        canvas.drawCircle(Offset(w * 0.50, h * 0.36), w * 0.12, paint);
        canvas.drawCircle(Offset(w * 0.34, h * 0.52), w * 0.12, paint);
        canvas.drawCircle(Offset(w * 0.66, h * 0.52), w * 0.12, paint);
        canvas.drawCircle(Offset(w * 0.50, h * 0.68), w * 0.12, paint);
        canvas.drawCircle(Offset(w * 0.50, h * 0.84), w * 0.10, paint);
        canvas.drawLine(Offset(w * 0.50, h * 0.24), Offset(w * 0.65, h * 0.10), paint);
        break;
      case 'moon_vector':
      case 'moon':
        final path = Path()
          ..addArc(
            Rect.fromCircle(center: Offset(w * 0.5, h * 0.5), radius: w * 0.34),
            0.4,
            4.2,
          );
        canvas.drawPath(path, paint);
        break;
      case 'sun_vector':
      case 'sun':
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.22, paint);
        canvas.drawLine(Offset(w * 0.5, h * 0.12), Offset(w * 0.5, h * 0.20), paint);
        canvas.drawLine(Offset(w * 0.5, h * 0.80), Offset(w * 0.5, h * 0.88), paint);
        canvas.drawLine(Offset(w * 0.12, h * 0.5), Offset(w * 0.20, h * 0.5), paint);
        canvas.drawLine(Offset(w * 0.80, h * 0.5), Offset(w * 0.88, h * 0.5), paint);
        break;
      case 'lucide_user_vector':
      case 'user':
        canvas.drawCircle(Offset(w * 0.5, h * 0.34), w * 0.18, paint);
        canvas.drawArc(
          Rect.fromLTWH(w * 0.20, h * 0.58, w * 0.60, h * 0.36),
          3.14,
          3.14,
          false,
          paint,
        );
        break;
      case 'lucide_scan_vector':
      case 'scan':
        canvas.drawLine(Offset(w * 0.15, h * 0.32), Offset(w * 0.15, h * 0.15), paint);
        canvas.drawLine(Offset(w * 0.15, h * 0.15), Offset(w * 0.32, h * 0.15), paint);
        canvas.drawLine(Offset(w * 0.85, h * 0.32), Offset(w * 0.85, h * 0.15), paint);
        canvas.drawLine(Offset(w * 0.85, h * 0.15), Offset(w * 0.68, h * 0.15), paint);
        canvas.drawLine(Offset(w * 0.15, h * 0.68), Offset(w * 0.15, h * 0.85), paint);
        canvas.drawLine(Offset(w * 0.15, h * 0.85), Offset(w * 0.32, h * 0.85), paint);
        canvas.drawLine(Offset(w * 0.85, h * 0.68), Offset(w * 0.85, h * 0.85), paint);
        canvas.drawLine(Offset(w * 0.85, h * 0.85), Offset(w * 0.68, h * 0.85), paint);
        break;
      case 'lucide_history_vector':
      case 'history':
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.36, paint);
        canvas.drawLine(Offset(w * 0.5, h * 0.30), Offset(w * 0.5, h * 0.52), paint);
        canvas.drawLine(Offset(w * 0.5, h * 0.52), Offset(w * 0.66, h * 0.62), paint);
        break;
      case 'lucide_bot_vector':
      case 'bot':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.18, h * 0.32, w * 0.64, h * 0.48),
            Radius.circular(w * 0.10),
          ),
          paint,
        );
        canvas.drawLine(Offset(w * 0.5, h * 0.16), Offset(w * 0.5, h * 0.32), paint);
        canvas.drawCircle(Offset(w * 0.38, h * 0.54), w * 0.04, paint);
        canvas.drawCircle(Offset(w * 0.62, h * 0.54), w * 0.04, paint);
        break;
      case 'lucide_droplet_vector':
      case 'droplet':
        final drop = Path()
          ..moveTo(w * 0.5, h * 0.14)
          ..quadraticBezierTo(w * 0.82, h * 0.52, w * 0.5, h * 0.86)
          ..quadraticBezierTo(w * 0.18, h * 0.52, w * 0.5, h * 0.14);
        canvas.drawPath(drop, paint);
        break;
      case 'arrow_left':
        canvas.drawLine(Offset(w * 0.78, h * 0.5), Offset(w * 0.22, h * 0.5), paint);
        canvas.drawLine(Offset(w * 0.46, h * 0.26), Offset(w * 0.22, h * 0.5), paint);
        canvas.drawLine(Offset(w * 0.46, h * 0.74), Offset(w * 0.22, h * 0.5), paint);
        break;
      case 'check':
        canvas.drawLine(Offset(w * 0.20, h * 0.52), Offset(w * 0.42, h * 0.74), paint);
        canvas.drawLine(Offset(w * 0.42, h * 0.74), Offset(w * 0.80, h * 0.28), paint);
        break;
      default:
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.30, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LucideLineVectorPainter oldDelegate) {
    return oldDelegate.iconKey != iconKey ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
