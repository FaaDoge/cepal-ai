import 'package:flutter/material.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';

/// Barra inferior de 3 controles circulares exactos a Stitch (`01-escaner-foliar.html`):
/// Izquierda: Galería (Lime #D4E990, 64x64 dp)
/// Centro: Obturador (Berry #902C4E, 96x96 dp)
/// Derecha: Ajustes de cámara (Berry Container #F6E1E8, 64x64 dp)
class ScannerBottomControlBar extends StatelessWidget {
  const ScannerBottomControlBar({
    super.key,
    required this.isEnabled,
    required this.onTapGallery,
    required this.onTapShutter,
    required this.onTapSettings,
  });

  final bool isEnabled;
  final VoidCallback onTapGallery;
  final VoidCallback onTapShutter;
  final VoidCallback onTapSettings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Izquierda: Botón Galería (Lime 64x64 dp)
          SizedBox(
            width: 64.0,
            height: 64.0,
            child: Material(
              color: CepalThemeTokens.lime,
              shape: const CircleBorder(
                side: BorderSide(color: CepalThemeTokens.limeHover, width: 2.0),
              ),
              child: InkWell(
                key: const Key('scanner_gallery_btn'),
                customBorder: const CircleBorder(),
                onTap: isEnabled ? onTapGallery : null,
                child: const Center(
                  child: CepalVectorIcon(
                    iconKey: 'lucide_scan_vector',
                    color: CepalThemeTokens.onLimeText,
                    size: 24.0,
                  ),
                ),
              ),
            ),
          ),

          // Centro: Botón Obturador Primario (Berry 96x96 dp)
          SizedBox(
            width: 96.0,
            height: 96.0,
            child: Material(
              color: CepalThemeTokens.berry,
              shape: const CircleBorder(
                side: BorderSide(color: Colors.white, width: 4.0),
              ),
              elevation: 4.0,
              child: InkWell(
                key: const Key('scanner_shutter_btn'),
                customBorder: const CircleBorder(),
                onTap: isEnabled ? onTapShutter : null,
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white54, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: const CepalVectorIcon(
                      iconKey: 'lucide_scan_vector',
                      color: Colors.white,
                      size: 32.0,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Derecha: Botón Ajustes de Cámara (Berry Container 64x64 dp)
          SizedBox(
            width: 64.0,
            height: 64.0,
            child: Material(
              color: CepalThemeTokens.berryContainer,
              shape: CircleBorder(
                side: BorderSide(
                  color: CepalThemeTokens.berry.withValues(alpha: 0.25),
                  width: 2.0,
                ),
              ),
              child: InkWell(
                key: const Key('scanner_settings_btn'),
                customBorder: const CircleBorder(),
                onTap: isEnabled ? onTapSettings : null,
                child: const Center(
                  child: CepalVectorIcon(
                    iconKey: 'lucide_menu_vector',
                    color: CepalThemeTokens.berry,
                    size: 24.0,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
