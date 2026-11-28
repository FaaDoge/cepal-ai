import 'package:flutter/material.dart';
import '../../controllers/scanner/foliar_scanner_controller.dart';
import 'camera_settings_bottom_sheet.dart';
import 'scanner_analysis_progress_overlay.dart';
import 'scanner_bottom_control_bar.dart';
import 'scanner_viewport_overlay.dart';

/// Pantalla principal del Escáner Foliar (HU-03 / SPEC-003).
class FoliarScannerScreen extends StatelessWidget {
  const FoliarScannerScreen({
    super.key,
    required this.controller,
    this.hoy = '2026-11-28T12:00:00-04:00',
  });

  final FoliarScannerController controller;
  final String hoy;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final stateMap = controller.stateMap;
        final topPills = stateMap['topPills'] as List<dynamic>;
        final isProcessing = stateMap['isProgressVisible'] as bool;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (controller.isSettingsOpen) ...[
                  CameraSettingsBottomSheet(
                    parameters: controller.cameraParameters,
                    onSelectFlash: (flash) =>
                        controller.updateFlashMode(flash, hoy),
                    onSelectZoom: (zoom) =>
                        controller.updateZoomLevel(zoom, hoy),
                    onSelectPlot: (block, lot) =>
                        controller.selectPlot(block, lot, hoy),
                  ),
                  const SizedBox(height: 12.0),
                ],
                SizedBox(
                  height: 360.0,
                  child: ScannerViewportOverlay(
                    visorPillLabel: topPills[0] as String,
                    lightPillLabel: topPills[1] as String,
                    reminderBannerText:
                        stateMap['bottomReminderBanner'] as String,
                  ),
                ),
                const SizedBox(height: 12.0),
                ScannerAnalysisProgressOverlay(
                  isVisible: isProcessing,
                  progressPercent: stateMap['progressPercent'] as int,
                  stageLabel: stateMap['stageLabel'] as String,
                ),
                const SizedBox(height: 8.0),
                ScannerBottomControlBar(
                  isEnabled: !isProcessing,
                  onTapGallery: () => controller.triggerCaptureOrGallery(
                    source: 'gallery_picker',
                    hoy: hoy,
                  ),
                  onTapShutter: () => controller.triggerCaptureOrGallery(
                    source: 'camera_shutter',
                    hoy: hoy,
                  ),
                  onTapSettings: controller.toggleSettingsPanel,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
