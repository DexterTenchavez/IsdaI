import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Light or Dark theme, saved on the device.
class ThemeController extends ChangeNotifier {
  ThemeController._();
  static final ThemeController instance = ThemeController._();
  static const String _key = 'app_theme';

  ThemeMode _mode = ThemeMode.light;
  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _mode = prefs.getString(_key) == 'dark'
          ? ThemeMode.dark
          : ThemeMode.light;
    } catch (_) {}
  }

  Future<void> set(ThemeMode mode) async {
    final next = mode == ThemeMode.dark ? ThemeMode.dark : ThemeMode.light;
    if (next == _mode) return;
    _mode = next;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, next == ThemeMode.dark ? 'dark' : 'light');
    } catch (_) {}
  }
}

/// Text size from 75% to 130% in steps of 5%.
class TextSizeController extends ChangeNotifier {
  TextSizeController._();
  static final TextSizeController instance = TextSizeController._();
  static const String _key = 'app_text_size';

  static const double min = 0.75;
  static const double max = 1.3;
  static const int steps = 11;

  double _scale = 1.0;
  double get scale => _scale;
  String get label => '${(_scale * 100).round()}%';

  static double _clean(double value) =>
      (value.clamp(min, max).toDouble() * 20).round() / 20;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _scale = _clean(prefs.getDouble(_key) ?? 1.0);
    } catch (_) {}
  }

  Future<void> set(double value) async {
    final next = _clean(value);
    if (next == _scale) return;
    _scale = next;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_key, next);
    } catch (_) {}
  }
}
