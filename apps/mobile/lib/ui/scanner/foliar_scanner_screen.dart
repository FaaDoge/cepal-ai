import 'package:flutter/material.dart';
import '../../controllers/scanner/foliar_scanner_controller.dart';
import '../theme/cepal_theme_tokens.dart';
import 'camera_settings_bottom_sheet.dart';
import 'scanner_bottom_control_bar.dart';
import 'scanner_viewport_overlay.dart';

/// Pantalla principal del Escáner Foliar a pantalla completa con cámara en vivo (HU-03 / SPEC-003).
class FoliarScannerScreen extends StatefulWidget {
  const FoliarScannerScreen({
    super.key,
    required this.controller,
    this.hoy = '2026-11-28T12:00:00-04:00',
  });

  final FoliarScannerController controller;
  final String hoy;

  @override
  State<FoliarScannerScreen> createState() => _FoliarScannerScreenState();
}

class _FoliarScannerScreenState extends State<FoliarScannerScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.initializeNativeCamera();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final stateMap = widget.controller.stateMap;
        final topPills = stateMap['topPills'] as List<dynamic>;
        final isProcessing = stateMap['isProgressVisible'] as bool;
        final warning = widget.controller.warningMessage;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12.0, 8.0, 12.0, 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.controller.isSettingsOpen) ...[
                  CameraSettingsBottomSheet(
                    parameters: widget.controller.cameraParameters,
                    onSelectFlash: (flash) =>
                        widget.controller.updateFlashMode(flash, widget.hoy),
                    onSelectZoom: (zoom) =>
                        widget.controller.updateZoomLevel(zoom, widget.hoy),
                    onSelectPlot: (block, lot) =>
                        widget.controller.selectPlot(block, lot, widget.hoy),
                  ),
                  const SizedBox(height: 8.0),
                ],
                if (warning != null && warning.isNotEmpty) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 8.0),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 10.0,
                    ),
                    decoration: BoxDecoration(
                      color: CepalThemeTokens.errorBg,
                      borderRadius: BorderRadius.circular(14.0),
                      border: Border.all(color: CepalThemeTokens.errorBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: CepalThemeTokens.error,
                          size: 20.0,
                        ),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: Text(
                            warning,
                            style: const TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w700,
                              color: CepalThemeTokens.error,
                            ),
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.close,
                            size: 18.0,
                            color: CepalThemeTokens.error,
                          ),
                          onPressed: widget.controller.clearWarning,
                        ),
                      ],
                    ),
                  ),
                ],
                // Visor de Cámara expandido ocupando la mayor parte de la pantalla
                Expanded(
                  child: ScannerViewportOverlay(
                    visorPillLabel: topPills[0] as String,
                    lightPillLabel: topPills[1] as String,
                    reminderBannerText:
                        stateMap['bottomReminderBanner'] as String,
                    cameraTextureId: widget.controller.cameraTextureId,
                    sensorOrientation: widget.controller.sensorOrientation,
                    blockAndLotBadge: null,
                    isProcessing: isProcessing,
                    processingStageLabel:
                        widget.controller.liveStageMessage ??
                        (stateMap['stageLabel'] as String),
                    capturedImageBase64: widget.controller.capturedImageBase64,
                  ),
                ),
                const SizedBox(height: 8.0),
                ScannerBottomControlBar(
                  isEnabled: !isProcessing,
                  onTapGallery: () =>
                      widget.controller.triggerCaptureOrGallery(
                        source: 'gallery_picker',
                        hoy: widget.hoy,
                      ),
                  onTapShutter: () =>
                      widget.controller.triggerCaptureOrGallery(
                        source: 'camera_shutter',
                        hoy: widget.hoy,
                      ),
                  onTapSettings: widget.controller.toggleSettingsPanel,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
