import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cepal_vid_mobile/controllers/drawer/reference_drawer_controller.dart';
import 'package:cepal_vid_mobile/data/drawer/mock_system_reference_repository.dart';
import 'package:cepal_vid_mobile/ui/drawer/cepal_reference_drawer.dart';

void main() {
  const hoy = '2026-11-28T12:00:00-04:00';

  testWidgets(
    'SPEC-002 (HU-02): Panel lateral muestra Catálogo Cepal, Diagnóstico Offline, libera caché temporal sin borrar informes y muestra Guía y Soporte',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = MockSystemReferenceRepository();
      final controller = ReferenceDrawerController(
        repository: repo,
        initialHoy: hoy,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 390,
              height: 1200,
              child: CepalReferenceDrawer(
                controller: controller,
                hoy: hoy,
              ),
            ),
          ),
        ),
      );

      // Cabecera y Diagnóstico Offline (CA-01, CA-02)
      expect(find.text('Catálogo Cepal'), findsOneWidget);
      expect(find.text('Activo offline'), findsOneWidget);
      expect(find.text('Offline (Aislado)'), findsOneWidget);
      expect(find.text('4 informes'), findsOneWidget);

      // Guía de Captura en Campo (CA-03)
      expect(
        find.text('Iluminación óptima y sin sombras duras'),
        findsOneWidget,
      );
      expect(
        find.text('Encuadre foliar centrado a 15-20 cm'),
        findsOneWidget,
      );
      expect(
        find.text('Enfoque nítido y revisión del reverso de la hoja'),
        findsOneWidget,
      );

      // Desplegar Catálogo de Enfermedades (CA-01)
      await tester.tap(find.byKey(const Key('drawer_catalog_toggle_btn')));
      await tester.pump();
      expect(find.text('Mildiu'), findsOneWidget);
      expect(find.text('Oídio'), findsOneWidget);
      expect(find.text('Podredumbre Gris / Botrytis'), findsOneWidget);
      expect(find.text('Hoja Sana'), findsOneWidget);

      // Liberar caché temporal a 0 MB sin borrar los 4 informes guardados (CA-02, CA-05)
      expect(controller.status.tempCacheSizeBytes, greaterThan(0));
      await tester.ensureVisible(
        find.byKey(const Key('drawer_clear_temp_cache_btn')),
      );
      await tester.tap(find.byKey(const Key('drawer_clear_temp_cache_btn')));
      await tester.pump();
      expect(controller.status.tempCacheSizeBytes, 0);
      expect(controller.status.savedReportsCount, 4);
      expect(find.text('Caché liberada'), findsOneWidget);
    },
  );
}
