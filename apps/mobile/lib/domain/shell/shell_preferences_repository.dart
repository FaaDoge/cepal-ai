import 'app_shell_preferences.dart';

abstract class ShellPreferencesRepository {
  AppShellPreferences getPreferences();
  void savePreferences(AppShellPreferences preferences);
}
