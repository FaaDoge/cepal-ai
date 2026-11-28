import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cepal_vid_mobile/controllers/irrigation/irrigation_control_controller.dart';
import 'package:cepal_vid_mobile/data/irrigation/mock_irrigation_repository.dart';
import 'package:cepal_vid_mobile/ui/irrigation/irrigation_control_screen.dart';

void main() {
  const hoy = '2026-11-28T12:00:00-04:00';

  testWidgets(
    'SPEC-007 (HU-07): Control de Riegos muestra panel superior general, tarjetas por parcela (Activo, Programado, En pausa), alterna Iniciar/Pausar y registra Nuevo Turno',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = MockIrrigationRepository();
      final controller = IrrigationControlController(
        repository: repo,
        initialHoy: hoy,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: IrrigationControlScreen(
              controller: controller,
              hoy: hoy,
            ),
          ),
        ),
      );

      // CA-01: Panel superior de estado general
      expect(find.text('ESTADO GENERAL DE RIEGO'), findsOneWidget);
      expect(
        find.byKey(const Key('irrigation_active_zones_count')),
        findsOneWidget,
      );
      expect(find.text('de 3 zonas activas'), findsOneWidget);
      expect(
        find.text('Humedad promedio del suelo: 62%'),
        findsOneWidget,
      );
      expect(find.text('Próximo: 18:30'), findsOneWidget);

      // CA-02: Tarjetas por zona y parcela
      expect(find.text('Cuartel Norte - Cabernet'), findsOneWidget);
      expect(find.text('Cuartel Sur - Merlot'), findsOneWidget);
      expect(find.text('Parral Este - Chardonnay'), findsOneWidget);

      // CA-03 & CA-04: Pausar turno activo (Cuartel Norte pasa de Activo a En pausa)
      expect(controller.overview.activeZonesCount, 1);
      await tester.tap(find.byKey(const Key('irrigation_toggle_btn_ZONE-1')));
      await tester.pump();
      expect(controller.overview.activeZonesCount, 0);

      // Registrar un Nuevo Turno
      await tester.tap(find.byKey(const Key('irrigation_new_shift_btn')));
      await tester.pump();
      expect(find.byKey(const Key('irrigation_shift_modal')), findsOneWidget);
      await tester.tap(find.byKey(const Key('irrigation_modal_save_btn')));
      await tester.pump();
      expect(controller.parcels.length, 4);
    },
  );
}
