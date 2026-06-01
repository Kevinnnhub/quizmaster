import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Tracks the current ThemeMode and persists it across launches via
// shared_preferences. The initial value is passed in by main() after loading
// from disk, so the app never flashes the wrong theme on startup.
class ThemeModeProvider extends ChangeNotifier {
  static const String _prefsKey = 'theme_mode';

  ThemeModeProvider({ThemeMode initial = ThemeMode.system}) : _mode = initial;

  ThemeMode _mode;
  ThemeMode get mode => _mode;

  Future<void> set(ThemeMode mode) async {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
    await _persist();
  }

  Future<void> cycle() async {
    switch (_mode) {
      case ThemeMode.system:
        _mode = ThemeMode.light;
        break;
      case ThemeMode.light:
        _mode = ThemeMode.dark;
        break;
      case ThemeMode.dark:
        _mode = ThemeMode.system;
        break;
    }
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, _modeToString(_mode));
  }

  // ---- Static helpers used by main() before the app builds ----------------

  static Future<ThemeMode> loadInitial() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    return _modeFromString(raw);
  }

  static String _modeToString(ThemeMode mode) => switch (mode) {
        ThemeMode.system => 'system',
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
      };

  static ThemeMode _modeFromString(String? raw) => switch (raw) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
}
