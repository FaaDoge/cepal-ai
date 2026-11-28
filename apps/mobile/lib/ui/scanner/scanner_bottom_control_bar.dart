import 'package:flutter/material.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';

/// Barra inferior de 3 controles del Escáner Foliar:
/// Izquierda: Subir foto desde Galería (Lime #D4E990, icono de galería de fotos)
/// Centro: Obturador de Cámara (Berry #902C4E, icono de cámara)
/// Derecha: Ajustes de cámara y cuartel (Berry Container #F6E1E8, icono de ajustes)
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
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Izquierda: Botón Subir Foto / Galería (Lime 60x60 dp)
          SizedBox(
            width: 60.0,
            height: 60.0,
            child: Material(
              color: CepalThemeTokens.lime,
              shape: const CircleBorder(
                side: BorderSide(
                  color: CepalThemeTokens.limeHover,
                  width: 2.0,
                ),
              ),
              child: InkWell(
                key: const Key('scanner_gallery_btn'),
                customBorder: const CircleBorder(),
                onTap: isEnabled ? onTapGallery : null,
                child: const Center(
                  child: CepalVectorIcon(
                    iconKey: 'lucide_image_vector',
                    color: CepalThemeTokens.onLimeText,
                    size: 26.0,
                  ),
                ),
              ),
            ),
          ),

          // Centro: Botón Obturador Primario (Berry 84x84 dp)
          SizedBox(
            width: 84.0,
            height: 84.0,
            child: Material(
              color: isEnabled
                  ? CepalThemeTokens.berry
                  : CepalThemeTokens.berry.withValues(alpha: 0.5),
              shape: const CircleBorder(
                side: BorderSide(color: Colors.white, width: 4.0),
              ),
              elevation: 4.0,
              child: InkWell(
                key: const Key('scanner_shutter_btn'),
                customBorder: const CircleBorder(),
                onTap: isEnabled ? onTapShutter : null,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white54, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: const CepalVectorIcon(
                      iconKey: 'lucide_camera_vector',
                      color: Colors.white,
                      size: 32.0,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Derecha: Botón Ajustes de Cámara y Cuartel (Berry Container 60x60 dp)
          SizedBox(
            width: 60.0,
            height: 60.0,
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
                    iconKey: 'lucide_sliders_vector',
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
