import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stalkwise/theme/app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider._() {
    AppTheme.syncWithMode(_isDarkMode);
  }

  static const _themeKey = 'isDarkMode';
  static final ThemeProvider instance = ThemeProvider._();

  bool _isDarkMode = true;
  bool _initialized = false;

  bool get isDarkMode => _isDarkMode;
  bool get isInitialized => _initialized;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_themeKey) ?? true;
    AppTheme.syncWithMode(_isDarkMode);
    _initialized = true;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    await setTheme(!_isDarkMode);
  }

  Future<void> setTheme(bool isDark) async {
    if (_isDarkMode == isDark && _initialized) {
      AppTheme.syncWithMode(_isDarkMode);
      notifyListeners();
      return;
    }

    _isDarkMode = isDark;
    AppTheme.syncWithMode(_isDarkMode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkMode);
    _initialized = true;
    notifyListeners();
  }
}
