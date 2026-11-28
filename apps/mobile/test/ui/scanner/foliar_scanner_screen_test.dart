import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cepal_vid_mobile/controllers/scanner/foliar_scanner_controller.dart';
import 'package:cepal_vid_mobile/data/scanner/mock_foliar_scanner_repository.dart';
import 'package:cepal_vid_mobile/ui/scanner/foliar_scanner_screen.dart';

void main() {
  const hoy = '2026-11-28T12:00:00-04:00';

  testWidgets(
    'SPEC-003 (HU-03): Escáner Foliar muestra Visor Activo, Luz Óptima, recordatorio foliar, ajustes de cámara y redirige tras capturar',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      String? redirectedDictamenId;
      final repo = MockFoliarScannerRepository();
      final controller = FoliarScannerController(
        repository: repo,
        initialHoy: hoy,
        onRedirectToDictamen: (dictamenId, _) {
          redirectedDictamenId = dictamenId;
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FoliarScannerScreen(
              controller: controller,
              hoy: hoy,
            ),
          ),
        ),
      );

      // CA-01: Etiquetas superiores y recordatorio foliar
      expect(find.text('Visor Activo'), findsOneWidget);
      expect(find.text('Luz Óptima'), findsOneWidget);
      expect(find.text('Enfoque únicamente hojas de vid'), findsOneWidget);

      // CA-02: Controles inferiores (Galería, Obturador, Ajustes)
      expect(find.byKey(const Key('scanner_gallery_btn')), findsOneWidget);
      expect(find.byKey(const Key('scanner_shutter_btn')), findsOneWidget);
      expect(find.byKey(const Key('scanner_settings_btn')), findsOneWidget);

      // Abrir panel de ajustes y cambiar zoom a 1.5x
      await tester.tap(find.byKey(const Key('scanner_settings_btn')));
      await tester.pump();
      expect(
        find.byKey(const Key('scanner_camera_settings_panel')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('scanner_zoom_1.5x_btn')));
      await tester.pump();
      expect(controller.cameraParameters.zoomLevel, 1.5);

      // CA-03: Capturar foto y redirigir a Historial con el Dictamen generado
      await tester.ensureVisible(find.byKey(const Key('scanner_shutter_btn')));
      await tester.tap(find.byKey(const Key('scanner_shutter_btn')));
      await tester.pump();
      expect(redirectedDictamenId, 'DIC-2026-0042');
    },
  );
}
