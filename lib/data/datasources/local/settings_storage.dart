import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists user settings using SharedPreferences.
class SettingsStorage {
  static const String _themeModeKey = 'theme_mode';

  final SharedPreferences _prefs;

  SettingsStorage(this._prefs);

  ThemeMode getThemeMode() {
    final value = _prefs.getString(_themeModeKey);
    return _themeModeFromString(value);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeModeKey, mode.name);
  }

  ThemeMode _themeModeFromString(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
