import 'package:flutter/material.dart';
import '../../controllers/dictamen/dictamen_report_controller.dart';
import '../../controllers/history/history_list_controller.dart';
import '../dictamen/dictamen_report_view.dart';
import 'history_search_and_filters_bar.dart';
import 'sanitary_summary_card_widget.dart';
import 'saved_dictamen_list_card.dart';

/// Pantalla principal del Historial Local con resumen sanitario, búsqueda, filtros
/// y apertura integrada del Informe de Dictamen (HU-05 + HU-04).
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.historyController,
    this.dictamenController,
    this.hoy = '2026-11-28T12:00:00-04:00',
  });

  final HistoryListController historyController;
  final DictamenReportController? dictamenController;
  final String hoy;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: historyController,
      builder: (context, _) {
        if (historyController.isViewingDictamenDetail &&
            dictamenController != null) {
          return DictamenReportView(
            controller: dictamenController!,
            hoy: hoy,
          );
        }

        final cards = historyController.filteredCards;

        return SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: cards.isEmpty ? 3 : cards.length + 2,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14.0),
                  child: SanitarySummaryCardWidget(
                    distribution: historyController.distribution,
                  ),
                );
              }
              if (index == 1) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14.0),
                  child: HistorySearchAndFiltersBar(
                    searchQuery: historyController.searchQuery,
                    selectedCategory: historyController.selectedCategory,
                    onSearchChanged: (q) =>
                        historyController.updateSearchQuery(q, hoy),
                    onSelectCategory: (cat) =>
                        historyController.selectCategory(cat, hoy),
                  ),
                );
              }

              if (cards.isEmpty) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 32.0,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24.0),
                    border: Border.all(color: const Color(0xFFE5E2DC)),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.document_scanner_outlined,
                        size: 44.0,
                        color: Color(0xFF902C4E),
                      ),
                      SizedBox(height: 12.0),
                      Text(
                        'Sin escaneos registrados todavía',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1C19),
                        ),
                      ),
                      SizedBox(height: 6.0),
                      Text(
                        'Capture o cargue una foto de hoja de vid en la pestaña Escanear para generar y guardar su primer dictamen real.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF5A5D58),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final item = cards[index - 2];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: SavedDictamenListCard(
                  summary: item,
                  onViewDictamen: () {
                    dictamenController?.loadDictamen(item.dictamenId, hoy);
                    historyController.openDictamenDetail(item.dictamenId, hoy);
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}
