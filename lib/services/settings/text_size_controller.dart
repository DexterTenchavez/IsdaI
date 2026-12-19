import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The text size the user picked in Settings (90% to 130%).
/// Saved on the device. main.dart multiplies every text in the app by it.
class TextSizeController extends ChangeNotifier {
  TextSizeController._();
  static final TextSizeController instance = TextSizeController._();

  static const String _key = 'app_text_size';

  /// Slider range: 0.9, 1.0, 1.1, 1.2, 1.3
  static const double min = 0.9;
  static const double max = 1.3;
  static const int steps = 4;

  double _scale = 1.0;
  double get scale => _scale;

  /// For example "110%".
  String get label => '${(_scale * 100).round()}%';

  static double _clean(double value) =>
      (value.clamp(min, max).toDouble() * 10).round() / 10;

  /// Call once before runApp.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _scale = _clean(prefs.getDouble(_key) ?? 1.0);
    } catch (_) {
      _scale = 1.0;
    }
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
