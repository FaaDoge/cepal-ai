import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cepal_vid_mobile/controllers/brixy_chat/brixy_chat_controller.dart';
import 'package:cepal_vid_mobile/data/brixy_chat/mock_brixy_chat_repository.dart';
import 'package:cepal_vid_mobile/ui/brixy_chat/brixy_chat_screen.dart';

void main() {
  const hoy = '2026-11-28T12:00:00-04:00';

  testWidgets(
    'SPEC-006 (HU-06): Brixy IA muestra cabecera con disponibilidad y versión, burbujas con tarjetas de acción y responde a sugerencias rápidas (Dosis azufre Oídio, Riego en envero)',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = MockBrixyChatRepository();
      final controller = BrixyChatController(
        repository: repo,
        initialHoy: hoy,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BrixyChatScreen(
              controller: controller,
              hoy: hoy,
            ),
          ),
        ),
      );

      // CA-01: Cabecera de estado del asistente
      expect(find.text('Brixy IA'), findsOneWidget);
      expect(find.text('En línea · Asistente Vitivinícola'), findsOneWidget);
      expect(find.text('Agro v2.4'), findsOneWidget);

      // CA-02: Tarjetas de acción en respuesta de Brixy
      expect(find.text('Aplicación preventiva cúprica'), findsOneWidget);
      expect(find.text('Manejo de vegetación'), findsOneWidget);
      expect(find.text('Monitoreo de humedad'), findsOneWidget);

      // CA-03: Sugerencias rápidas Dosis azufre Oídio y Riego en envero
      expect(find.text('Dosis azufre Oídio'), findsOneWidget);
      expect(find.text('Riego en envero'), findsOneWidget);

      final initialMsgCount = controller.messages.length;
      await tester.tap(find.byKey(const Key('brixy_suggestion_sug_oidio')));
      await tester.pump();
      expect(controller.messages.length, initialMsgCount + 2);
      expect(find.text('Aplicación preventiva de azufre'), findsWidgets);
    },
  );
}
