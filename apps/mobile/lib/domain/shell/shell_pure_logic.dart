import 'app_shell_preferences.dart';
import 'cepal_main_tab.dart';

/// Funciones puras deterministas del App Shell con "hoy" como parámetro explícito (SPEC-001).
class ShellPureLogic {
  const ShellPureLogic._();

  static Map<String, dynamic> resolveNextThemeMode(
    String currentThemeMode,
    String hoy,
  ) {
    final isCurrentlyDark = currentThemeMode == 'dark_cellar_low_glare';
    final nextThemeMode = isCurrentlyDark
        ? 'light_field_high_contrast'
        : 'dark_cellar_low_glare';
    return {
      'nextThemeMode': nextThemeMode,
      'topBarActionIconKey':
          nextThemeMode == 'dark_cellar_low_glare' ? 'sun_vector' : 'moon_vector',
      'toggledAtIso': hoy,
    };
  }

  static Map<String, dynamic> evaluateOperatorConnectionBadge(
    AppShellPreferences preferences,
    String hoy,
  ) {
    final nowDate = DateTime.parse(hoy);
    final lastSyncDate = DateTime.tryParse(preferences.lastSyncIso) ?? nowDate;
    final hoursSinceLastSync =
        nowDate.difference(lastSyncDate).inHours.clamp(0, 99999);
    final isOfflineReady = preferences.connectionStatus == 'offline_local_ready';

    return {
      'badgeLabel': isOfflineReady
          ? 'Offline · Respaldo Local Activo'
          : 'En línea · Sincronizado',
      'semanticStatus': 'healthy',
      'hoursSinceLastSync': hoursSinceLastSync,
      'syncStaleWarning': hoursSinceLastSync >= 24,
      'evaluatedAtIso': hoy,
    };
  }

  static Map<int, Map<String, dynamic>> buildBottomNavTabsMap(
    int activeTabIndex,
    String hoy,
  ) {
    final safeIndex = (activeTabIndex >= 0 && activeTabIndex <= 3)
        ? activeTabIndex
        : 0;
    final result = <int, Map<String, dynamic>>{};

    for (final tab in CepalMainTab.values) {
      final isSelected = tab.indexOrder == safeIndex;
      result[tab.indexOrder] = {
        'index': tab.indexOrder,
        'id': tab.id,
        'label': tab.label,
        'iconKey': tab.iconKey,
        'isSelected': isSelected,
        'bgColorHex': isSelected ? '#FFFFFF' : '#631D36',
        'fgColorHex': isSelected ? '#631D36' : '#FFFFFF',
        'minTouchDp': 48.0,
      };
    }
    return result;
  }

  static Map<String, dynamic> computeTabTransitionEffects(
    int previousTabIndex,
    int nextTabIndex,
    bool isDrawerOpen,
    String hoy,
  ) {
    final targetTabIndex =
        (nextTabIndex >= 0 && nextTabIndex <= 3) ? nextTabIndex : 0;
    final shouldPauseCameraStream = targetTabIndex != 0 || isDrawerOpen;

    return {
      'previousTabIndex': previousTabIndex,
      'targetTabIndex': targetTabIndex,
      'shouldPauseCameraStream': shouldPauseCameraStream,
      'shouldResumeCameraStream': !shouldPauseCameraStream,
      'transitionAtIso': hoy,
    };
  }

  static Map<String, dynamic> buildAppShellStateMap({
    required AppShellPreferences preferences,
    required bool isDrawerOpen,
    required String? pendingDictamenId,
    required String hoy,
  }) {
    final hasPendingDictamen =
        pendingDictamenId != null && pendingDictamenId.trim().isNotEmpty;
    final activeTabIndex = hasPendingDictamen
        ? 1
        : preferences.activeTabIndex.clamp(0, 3);
    final historySubView =
        hasPendingDictamen ? 'DICTAMEN_DETAIL' : 'HISTORY_LIST';
    final isDark = preferences.isDarkMode;

    final themeMap = {
      'mode': isDark ? 'dark_cellar_low_glare' : 'light_field_high_contrast',
      'canvasBgHex': isDark ? '#141110' : '#FAF7F5',
      'surfaceBgHex': isDark ? '#1E1918' : '#FFFFFF',
      'primaryBerryHex': isDark ? '#A93D63' : '#902C4E',
      'primaryBerryActiveHex': '#631D36',
      'secondaryLimeHex': '#D4E990',
      'onSecondaryLimeTextHex': '#2F3B12',
      'outlineSubtleHex': isDark ? '#38302D' : '#E7E0DC',
      'toggleButtonIconKey': isDark ? 'sun_vector' : 'moon_vector',
    };

    final badge = evaluateOperatorConnectionBadge(preferences, hoy);
    final bottomTabs = buildBottomNavTabsMap(activeTabIndex, hoy);
    final shouldPauseCameraStream = activeTabIndex != 0 || isDrawerOpen;

    return {
      'evaluatedAtIso': hoy,
      'activeTabIndex': activeTabIndex,
      'historySubView': historySubView,
      'pendingDictamenId': hasPendingDictamen ? pendingDictamenId : null,
      'shouldPauseCameraStream': shouldPauseCameraStream,
      'theme': themeMap,
      'connectionBadge': badge,
      'bottomTabs': bottomTabs,
    };
  }
}
