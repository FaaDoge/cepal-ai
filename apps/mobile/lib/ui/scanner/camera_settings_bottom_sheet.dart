import 'package:flutter/material.dart';
import '../../domain/scanner/camera_parameters.dart';
import '../theme/cepal_theme_tokens.dart';

/// Panel ligero de ajustes de cámara (Flash, Zoom y Cuartel/Lote) fiel a Stitch (HU-03).
class CameraSettingsBottomSheet extends StatelessWidget {
  const CameraSettingsBottomSheet({
    super.key,
    required this.parameters,
    required this.onSelectFlash,
    required this.onSelectZoom,
    required this.onSelectPlot,
  });

  final CameraParameters parameters;
  final ValueChanged<String> onSelectFlash;
  final ValueChanged<double> onSelectZoom;
  final void Function(String blockCode, String lotCode) onSelectPlot;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('scanner_camera_settings_panel'),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: CepalThemeTokens.surfaceLight,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Parámetros de Cámara y Lote',
            style: TextStyle(
              fontSize: 13.0,
              fontWeight: FontWeight.w700,
              color: CepalThemeTokens.onSurfaceLight,
            ),
          ),
          const SizedBox(height: 10.0),
          // Selector de Zoom (1.0x, 1.5x, 2.0x)
          Row(
            children: [1.0, 1.5, 2.0].map((z) {
              final selected = parameters.zoomLevel == z;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: OutlinedButton(
                    key: Key('scanner_zoom_${z}x_btn'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: selected
                          ? CepalThemeTokens.lime
                          : CepalThemeTokens.surfaceSunkenLight,
                      foregroundColor: selected
                          ? CepalThemeTokens.onLimeText
                          : CepalThemeTokens.onSurfaceLight,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => onSelectZoom(z),
                    child: Text(
                      '${z}x',
                      style: const TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(growable: false),
          ),
          const SizedBox(height: 8.0),
          // Selector de Flash (off, auto, torch)
          Row(
            children: [
              {'key': 'off', 'label': 'Flash Off'},
              {'key': 'auto', 'label': 'Flash Auto'},
              {'key': 'torch', 'label': 'Antorcha'},
            ].map((item) {
              final selected = parameters.flashMode == item['key'];
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: OutlinedButton(
                    key: Key('scanner_flash_${item['key']}_btn'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: selected
                          ? CepalThemeTokens.berry
                          : CepalThemeTokens.surfaceSunkenLight,
                      foregroundColor: selected
                          ? Colors.white
                          : CepalThemeTokens.onSurfaceLight,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => onSelectFlash(item['key']!),
                    child: Text(
                      item['label']!,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(growable: false),
          ),
          const SizedBox(height: 8.0),
          // Selector de Cuartel y Lote
          Wrap(
            spacing: 8.0,
            children: [
              _PlotChip(
                label: 'Cuartel Norte - Lote 4',
                isSelected: parameters.plotSummary == 'Cuartel Norte - Lote 4',
                onTap: () => onSelectPlot('Cuartel Norte', 'Lote 4'),
              ),
              _PlotChip(
                label: 'Cuartel Sur - Lote 2',
                isSelected: parameters.plotSummary == 'Cuartel Sur - Lote 2',
                onTap: () => onSelectPlot('Cuartel Sur', 'Lote 2'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlotChip extends StatelessWidget {
  const _PlotChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: isSelected
              ? CepalThemeTokens.onLimeText
              : CepalThemeTokens.onSurfaceLight,
        ),
      ),
      backgroundColor: isSelected
          ? CepalThemeTokens.lime
          : CepalThemeTokens.surfaceSunkenLight,
      shape: const StadiumBorder(),
      onPressed: onTap,
    );
  }
}
