import 'package:material_ui/material_ui.dart';

import '../services/settings_storage.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider._(this._storage, this._themeMode);

  static Future<SettingsProvider> load(SettingsStorage storage) async =>
      SettingsProvider._(storage, await storage.readThemeMode());

  final SettingsStorage _storage;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode);
  }
}
