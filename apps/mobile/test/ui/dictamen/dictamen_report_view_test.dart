import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cepal_vid_mobile/controllers/dictamen/dictamen_report_controller.dart';
import 'package:cepal_vid_mobile/data/dictamen/mock_local_dictamen_repository.dart';
import 'package:cepal_vid_mobile/domain/dictamen/foliar_dictamen_report.dart';
import 'package:cepal_vid_mobile/ui/dictamen/dictamen_report_view.dart';

void main() {
  const hoy = '2026-11-28T12:00:00-04:00';

  testWidgets(
    'SPEC-004 (HU-04): Informe de Dictamen muestra datos clínicos, alterna checklist de Plan de Manejo, guarda localmente y consulta a Brixy IA',
    (WidgetTester tester) async {
      BrixyConsultationContext? receivedContext;
      final repo = MockLocalDictamenRepository();
      final controller = DictamenReportController(
        repository: repo,
        initialHoy: hoy,
        onConsultBrixyWithContext: (ctx, _) {
          receivedContext = ctx;
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DictamenReportView(
              controller: controller,
              hoy: hoy,
            ),
          ),
        ),
      );

      // CA-02 & CA-03: Cabecera, imagen con etiquetas y resultados clínicos
      expect(find.text('Mildiu de la Vid'), findsOneWidget);
      expect(find.text('Plasmopara viticola'), findsOneWidget);
      expect(find.text('94% de confianza'), findsOneWidget);
      expect(find.text('Riesgo Alto'), findsOneWidget);
      expect(find.text('Plan de Manejo Agronómico'), findsOneWidget);

      // Marcar paso 1 del checklist agronómico
      expect(
        controller.activeReport.agronomicManagementPlan.first.isCompleted,
        isFalse,
      );
      await tester.ensureVisible(
        find.byKey(const Key('dictamen_plan_step_STEP-01')),
      );
      await tester.tap(find.byKey(const Key('dictamen_plan_step_STEP-01')));
      await tester.pump();
      expect(
        controller.activeReport.agronomicManagementPlan.first.isCompleted,
        isTrue,
      );

      // CA-04: Consultar a Brixy IA traslada el contexto del dictamen
      await tester.ensureVisible(
        find.byKey(const Key('dictamen_consult_brixy_btn')),
      );
      await tester.tap(find.byKey(const Key('dictamen_consult_brixy_btn')));
      await tester.pump();
      expect(receivedContext, isNotNull);
      expect(receivedContext!.pathogenCommonName, 'Mildiu de la Vid');

      // CA-04: Guardar Dictamen en almacenamiento local
      await tester.ensureVisible(
        find.byKey(const Key('dictamen_save_local_btn')),
      );
      await tester.tap(find.byKey(const Key('dictamen_save_local_btn')));
      await tester.pump();
      expect(find.text('Dictamen guardado en historial local'), findsOneWidget);
    },
  );
}
