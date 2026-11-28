import 'package:flutter/material.dart';

/// Iconografía clara y nítida para Cepal VidSana (Modo Claro/Oscuro, Cámara, Galería, IA y Riegos).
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

  IconData _mapKeyToIconData(String key) {
    switch (key) {
      case 'moon_vector':
      case 'moon':
        return Icons.dark_mode_rounded;
      case 'sun_vector':
      case 'sun':
      case 'sun_optimal_light':
        return Icons.light_mode_rounded;
      case 'lucide_menu_vector':
      case 'menu':
        return Icons.menu_rounded;
      case 'lucide_grape_vector':
      case 'grape':
        return Icons.eco_rounded;
      case 'lucide_user_vector':
      case 'user':
        return Icons.person_rounded;
      case 'lucide_image_vector':
      case 'gallery':
      case 'image':
        return Icons.photo_library_rounded;
      case 'lucide_camera_vector':
      case 'camera':
        return Icons.camera_alt_rounded;
      case 'lucide_sliders_vector':
      case 'settings':
        return Icons.tune_rounded;
      case 'lucide_scan_vector':
      case 'scan':
      case 'frame_15_20_cm':
        return Icons.center_focus_strong_rounded;
      case 'lucide_history_vector':
      case 'history':
        return Icons.history_rounded;
      case 'lucide_bot_vector':
      case 'bot':
        return Icons.smart_toy_rounded;
      case 'lucide_droplet_vector':
      case 'droplet':
        return Icons.water_drop_rounded;
      case 'arrow_left':
        return Icons.arrow_back_rounded;
      case 'check':
        return Icons.check_rounded;
      case 'spray_shield_vector':
        return Icons.shield_outlined;
      case 'vine_canopy_scissors_vector':
        return Icons.content_cut_rounded;
      case 'magnifying_leaf_vector':
      case 'leaf_underside_focus':
        return Icons.biotech_rounded;
      default:
        return Icons.eco_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveColor =
        color ?? IconTheme.of(context).color ?? const Color(0xFF1F1A18);
    return Icon(
      _mapKeyToIconData(iconKey),
      size: size,
      color: effectiveColor,
    );
  }
}
