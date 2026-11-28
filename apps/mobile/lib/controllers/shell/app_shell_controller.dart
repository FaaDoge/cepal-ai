import 'package:flutter/foundation.dart';
import '../../domain/shell/app_shell_preferences.dart';
import '../../domain/shell/cepal_main_tab.dart';
import '../../domain/shell/shell_preferences_repository.dart';
import '../../domain/shell/shell_pure_logic.dart';

class AppShellController extends ChangeNotifier {
  AppShellController({
    required ShellPreferencesRepository repository,
    String initialHoy = '2026-11-28T12:00:00-04:00',
  }) : _repository = repository,
       _hoy = initialHoy,
       _preferences = repository.getPreferences();

  final ShellPreferencesRepository _repository;
  AppShellPreferences _preferences;
  bool _isDrawerOpen = false;
  String? _pendingDictamenId;
  String _hoy;

  AppShellPreferences get preferences => _preferences;
  bool get isDarkMode => _preferences.isDarkMode;
  bool get isDrawerOpen => _isDrawerOpen;
  String? get pendingDictamenId => _pendingDictamenId;
  CepalMainTab get activeTab => CepalMainTab.fromIndex(_preferences.activeTabIndex);

  Map<String, dynamic> get stateMap => ShellPureLogic.buildAppShellStateMap(
        preferences: _preferences,
        isDrawerOpen: _isDrawerOpen,
        pendingDictamenId: _pendingDictamenId,
        hoy: _hoy,
      );

  bool get shouldPauseCameraStream =>
      stateMap['shouldPauseCameraStream'] as bool;

  void toggleThemeMode(String hoy) {
    _hoy = hoy;
    final next = ShellPureLogic.resolveNextThemeMode(_preferences.themeMode, hoy);
    _preferences = _preferences.copyWith(
      themeMode: next['nextThemeMode'] as String,
    );
    _repository.savePreferences(_preferences);
    notifyListeners();
  }

  void selectTab(CepalMainTab tab, String hoy) {
    _hoy = hoy;
    _pendingDictamenId = null;
    _preferences = _preferences.copyWith(activeTabIndex: tab.indexOrder);
    _repository.savePreferences(_preferences);
    notifyListeners();
  }

  void setDrawerOpen(bool isOpen, String hoy) {
    _hoy = hoy;
    _isDrawerOpen = isOpen;
    notifyListeners();
  }

  void redirectToHistoryWithDictamen(String dictamenId, String hoy) {
    _hoy = hoy;
    _pendingDictamenId = dictamenId;
    _preferences = _preferences.copyWith(
      activeTabIndex: CepalMainTab.history.indexOrder,
    );
    _repository.savePreferences(_preferences);
    notifyListeners();
  }

  void clearPendingDictamenView(String hoy) {
    _hoy = hoy;
    _pendingDictamenId = null;
    notifyListeners();
  }
}
