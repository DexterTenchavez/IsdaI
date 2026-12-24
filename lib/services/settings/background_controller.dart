import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Water colors for the background. [colors] = null keeps the app's own blue.
enum WaterColor {
  ocean('Ocean', 'Karagatan', null),
  lagoon('Lagoon', 'Laguna', [
    Color(0xFF26A69A),
    Color(0xFF00796B),
    Color(0xFF004D40),
  ]),
  reef('Reef', 'Bahura', [
    Color(0xFF7E78D2),
    Color(0xFF51489E),
    Color(0xFF2A2466),
  ]),
  sunset('Sunset', 'Takipsilim', [
    Color(0xFFD9776A),
    Color(0xFF8E4A78),
    Color(0xFF2E2A5E),
  ]),
  emerald('Emerald', 'Esmeralda', [
    Color(0xFF43A047),
    Color(0xFF2E7D32),
    Color(0xFF0F3D1B),
  ]),
  rose('Rose', 'Rosas', [
    Color(0xFFD81B60),
    Color(0xFFAD1457),
    Color(0xFF560027),
  ]),
  grape('Grape', 'Ubas', [
    Color(0xFF8E24AA),
    Color(0xFF6A1B9A),
    Color(0xFF2E0A4F),
  ]),
  mango('Mango', 'Mangga', [
    Color(0xFFE07B00),
    Color(0xFFB85C00),
    Color(0xFF5D2E00),
  ]),
  coral('Coral', 'Koral', [
    Color(0xFFE5533D),
    Color(0xFFB93524),
    Color(0xFF5C130C),
  ]),
  graphite('Graphite', 'Abo', [
    Color(0xFF616161),
    Color(0xFF424242),
    Color(0xFF171717),
  ]),
  deep('Deep sea', 'Laot', [
    Color(0xFF455A75),
    Color(0xFF263850),
    Color(0xFF0E1A2B),
  ]);

  final String en, tl;
  final List<Color>? colors;
  const WaterColor(this.en, this.tl, this.colors);
}

/// What moves in the background.
enum WaterMotion {
  fish('Fish and bubbles', 'Isda at bula'),
  bubbles('Bubbles only', 'Bula lang'),
  still('Plain', 'Payak');

  final String en, tl;
  const WaterMotion(this.en, this.tl);
}

class BackgroundController extends ChangeNotifier {
  BackgroundController._() {
    _load();
  }
  static final BackgroundController instance = BackgroundController._();

  WaterColor _color = WaterColor.ocean;
  WaterMotion _motion = WaterMotion.fish;
  WaterColor get color => _color;
  WaterMotion get motion => _motion;

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _color =
          WaterColor.values.asNameMap()[prefs.getString('bg_color')] ?? _color;
      _motion =
          WaterMotion.values.asNameMap()[prefs.getString('bg_motion')] ??
          _motion;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setColor(WaterColor value) async {
    _color = value;
    notifyListeners();
    await _save('bg_color', value.name);
  }

  Future<void> setMotion(WaterMotion value) async {
    _motion = value;
    notifyListeners();
    await _save('bg_motion', value.name);
  }

  Future<void> _save(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {}
  }
}
