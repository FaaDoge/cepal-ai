import 'package:flutter/foundation.dart';
import '../../domain/dictamen/foliar_dictamen_report.dart';
import '../../domain/dictamen/local_dictamen_repository.dart';
import '../../domain/history/history_pure_logic.dart';
import '../../domain/history/sanitary_distribution.dart';
import '../../domain/history/saved_dictamen_summary.dart';

class HistoryListController extends ChangeNotifier {
  HistoryListController({
    required LocalDictamenRepository repository,
    String initialHoy = '2026-11-28T12:00:00-04:00',
  }) : _repository = repository,
       _hoy = initialHoy;

  final LocalDictamenRepository _repository;
  String _hoy;
  HistoryFilterCategory _selectedCategory = HistoryFilterCategory.todas;
  String _searchQuery = '';
  String? _selectedDictamenId;

  HistoryFilterCategory get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  String? get selectedDictamenId => _selectedDictamenId;
  bool get isViewingDictamenDetail => _selectedDictamenId != null;

  List<FoliarDictamenReport> get allSavedRecords =>
      _repository.getAllSavedDictamenes();

  SanitaryDistribution get distribution =>
      HistoryPureLogic.computeSanitaryDistribution(allSavedRecords, _hoy);

  List<SavedDictamenSummary> get filteredCards =>
      HistoryPureLogic.filterAndSortHistoryRecords(
        savedRecords: allSavedRecords,
        categoryFilter: _selectedCategory,
        searchQuery: _searchQuery,
        hoy: _hoy,
      );

  void selectCategory(HistoryFilterCategory category, String hoy) {
    _hoy = hoy;
    _selectedCategory = category;
    notifyListeners();
  }

  void updateSearchQuery(String query, String hoy) {
    _hoy = hoy;
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters(String hoy) {
    _hoy = hoy;
    _selectedCategory = HistoryFilterCategory.todas;
    _searchQuery = '';
    notifyListeners();
  }

  void openDictamenDetail(String dictamenId, String hoy) {
    _hoy = hoy;
    _selectedDictamenId = dictamenId;
    notifyListeners();
  }

  void closeDictamenDetail(String hoy) {
    _hoy = hoy;
    _selectedDictamenId = null;
    notifyListeners();
  }
}
