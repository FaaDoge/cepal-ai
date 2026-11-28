/// Entidades de preferencias globales y estado del operador para la cabecera y navegación (HU-01).
class OperatorProfile {
  const OperatorProfile({
    required this.operatorId,
    required this.displayName,
    required this.assignedVineyard,
  });

  final String operatorId;
  final String displayName;
  final String assignedVineyard;
}

class AppShellPreferences {
  const AppShellPreferences({
    required this.themeMode,
    required this.activeTabIndex,
    required this.connectionStatus,
    required this.lastSyncIso,
    required this.operatorProfile,
  });

  final String themeMode; // 'light_field_high_contrast' | 'dark_cellar_low_glare'
  final int activeTabIndex; // 0..3
  final String connectionStatus; // 'offline_local_ready' | 'online_synced' | 'syncing'
  final String lastSyncIso;
  final OperatorProfile operatorProfile;

  bool get isDarkMode => themeMode == 'dark_cellar_low_glare';

  AppShellPreferences copyWith({
    String? themeMode,
    int? activeTabIndex,
    String? connectionStatus,
    String? lastSyncIso,
    OperatorProfile? operatorProfile,
  }) {
    return AppShellPreferences(
      themeMode: themeMode ?? this.themeMode,
      activeTabIndex: activeTabIndex ?? this.activeTabIndex,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      lastSyncIso: lastSyncIso ?? this.lastSyncIso,
      operatorProfile: operatorProfile ?? this.operatorProfile,
    );
  }
}
