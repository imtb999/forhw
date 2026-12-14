import 'package:flutter/material.dart';

import '../services/local_storage.dart';

/// Light / dark mode. The saved value is read synchronously in the
/// constructor, and main() builds this before runApp(), so the very first
/// frame already uses the right theme (no white flash in dark mode).
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._storage) : _isDark = _storage.isDarkMode ?? false;

  final LocalStorage _storage;
  bool _isDark;

  bool get isDark => _isDark;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> setDark(bool value) async {
    if (value == _isDark) return;
    _isDark = value;
    notifyListeners();
    await _storage.saveDarkMode(value);
  }

  Future<void> toggle() => setDark(!_isDark);
}
