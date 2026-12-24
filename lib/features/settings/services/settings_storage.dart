import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  const SettingsStorage(this._preferences);

  static const String _themeModeKey = 'settings.themeMode';

  final SharedPreferencesAsync _preferences;

  Future<ThemeMode> readThemeMode() async {
    try {
      final name = await _preferences.getString(_themeModeKey);
      return ThemeMode.values.asNameMap()[name] ?? ThemeMode.system;
    } catch (error) {
      debugPrint('Could not read settings: $error');
      return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    try {
      await _preferences.setString(_themeModeKey, mode.name);
    } catch (error) {
      debugPrint('Could not save settings: $error');
    }
  }
}
