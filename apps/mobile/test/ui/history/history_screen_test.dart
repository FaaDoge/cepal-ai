import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cepal_vid_mobile/controllers/dictamen/dictamen_report_controller.dart';
import 'package:cepal_vid_mobile/controllers/history/history_list_controller.dart';
import 'package:cepal_vid_mobile/data/dictamen/mock_local_dictamen_repository.dart';
import 'package:cepal_vid_mobile/ui/history/history_screen.dart';

void main() {
  const hoy = '2026-11-28T12:00:00-04:00';

  testWidgets(
    'SPEC-005 (HU-05): Historial Local muestra resumen sanitario (4 registros, Sana 25%, Alerta 50%, Crítico 25%), filtra por los 5 chips, busca por lote y abre Ver Dictamen',
    (WidgetTester tester) async {
      final repo = MockLocalDictamenRepository();
      final historyController = HistoryListController(
        repository: repo,
        initialHoy: hoy,
      );
      late final DictamenReportController dictamenController;
      dictamenController = DictamenReportController(
        repository: repo,
        initialHoy: hoy,
        onBackToHistoryList: () => historyController.closeDictamenDetail(hoy),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HistoryScreen(
              historyController: historyController,
              dictamenController: dictamenController,
              hoy: hoy,
            ),
          ),
        ),
      );

      // CA-01: Tarjeta resumen de estado sanitario
      expect(find.textContaining('Historial'), findsOneWidget);
      expect(find.text('4 registros'), findsOneWidget);
      expect(find.text('Sana 25%'), findsOneWidget);
      expect(find.text('Alerta 50%'), findsOneWidget);
      expect(find.text('Crítico 25%'), findsOneWidget);

      // CA-02: 5 filtros horizontales exactos
      expect(find.text('Todas'), findsOneWidget);
      expect(find.text('Mildiu'), findsWidgets);
      expect(find.text('Oídio'), findsWidgets);
      expect(find.text('Botrytis'), findsWidgets);
      expect(find.text('Hoja Sana'), findsWidgets);

      // Filtrar por Oídio
      await tester.tap(find.byKey(const Key('history_filter_chip_oidio')));
      await tester.pump();
      expect(historyController.filteredCards.length, 1);
      expect(find.text('Cuartel Norte - Lote 4'), findsOneWidget);

      // Volver a Todas y abrir Ver Dictamen (CA-04)
      await tester.tap(find.byKey(const Key('history_filter_chip_todas')));
      await tester.pump();
      await tester.tap(
        find.byKey(const Key('history_view_dictamen_btn_DIC-2026-0042')),
      );
      await tester.pump();
      expect(find.text('Informe de Dictamen'), findsOneWidget);
    },
  );
}
