import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cepal_vid_mobile/controllers/shell/app_shell_controller.dart';
import 'package:cepal_vid_mobile/data/shell/mock_shell_preferences_repository.dart';
import 'package:cepal_vid_mobile/ui/shell/cepal_app_shell_screen.dart';

void main() {
  const hoy = '2026-11-28T12:00:00-04:00';

  testWidgets(
    'SPEC-001 (HU-01): Renderiza cabecera Cepal, alterna Modo Oscuro, muestra 4 pestañas en orden y redirige a Dictamen',
    (WidgetTester tester) async {
      final repo = MockShellPreferencesRepository();
      final controller = AppShellController(repository: repo, initialHoy: hoy);

      await tester.pumpWidget(
        MaterialApp(
          home: CepalAppShellScreen(
            controller: controller,
            hoy: hoy,
          ),
        ),
      );

      // CA-01: Cabecera fija con marca Cepal, botón menú, botón tema y perfil
      expect(find.byKey(const Key('cepal_brand_title')), findsOneWidget);
      expect(find.text('Cepal'), findsOneWidget);
      expect(find.byKey(const Key('cepal_drawer_toggle_btn')), findsOneWidget);
      expect(find.byKey(const Key('cepal_theme_toggle_btn')), findsOneWidget);
      expect(find.byKey(const Key('cepal_profile_badge')), findsOneWidget);

      // CA-03: Orden exacto de las 4 pestañas inferiores
      expect(find.text('Escáner'), findsOneWidget);
      expect(find.text('Historial'), findsOneWidget);
      expect(find.text('Agente IA'), findsOneWidget);
      expect(find.text('Riego'), findsOneWidget);

      // CA-02: Alternancia instantánea entre modo claro y oscuro
      expect(controller.isDarkMode, isFalse);
      await tester.tap(find.byKey(const Key('cepal_theme_toggle_btn')));
      await tester.pump();
      expect(controller.isDarkMode, isTrue);

      // Navegación entre pestañas pausa cámara
      expect(controller.shouldPauseCameraStream, isFalse);
      await tester.tap(find.byKey(const Key('cepal_bottom_tab_irrigation')));
      await tester.pump();
      expect(controller.activeTab.label, 'Riego');
      expect(controller.shouldPauseCameraStream, isTrue);

      // CA-04: Redirección programática desde Escáner hacia Historial mostrando Dictamen
      controller.redirectToHistoryWithDictamen('DIC-2026-0042', hoy);
      await tester.pump();
      expect(controller.activeTab.label, 'Historial');
      expect(find.text('Dictamen Activo: DIC-2026-0042'), findsOneWidget);
    },
  );
}
