import '../../domain/shell/app_shell_preferences.dart';
import '../../domain/shell/shell_preferences_repository.dart';

class MockShellPreferencesRepository implements ShellPreferencesRepository {
  AppShellPreferences _preferences = const AppShellPreferences(
    themeMode: 'light_field_high_contrast',
    activeTabIndex: 0,
    connectionStatus: 'offline_local_ready',
    lastSyncIso: '2026-11-28T09:00:00-04:00',
    operatorProfile: OperatorProfile(
      operatorId: 'OP-01',
      displayName: 'Viticultor Campo',
      assignedVineyard: 'Cuartel Norte - Lote 4',
    ),
  );

  @override
  AppShellPreferences getPreferences() => _preferences;

  @override
  void savePreferences(AppShellPreferences preferences) {
    _preferences = preferences;
  }
}
