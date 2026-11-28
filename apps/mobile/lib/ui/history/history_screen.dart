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
            itemCount: cards.length + 2,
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
