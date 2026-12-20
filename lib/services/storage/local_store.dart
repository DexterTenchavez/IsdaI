import 'package:shared_preferences/shared_preferences.dart';

/// Remembers which screens already showed their first-time tour (SRS FR-01).
class GuideStore {
  static String _key(String id) => 'guide_seen_$id';

  /// True when the tour was already seen (or storage is not available, so
  /// users are not stuck seeing the tour every time).
  static Future<bool> isDone(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_key(id)) ?? false;
    } catch (_) {
      return true;
    }
  }

  static Future<void> markDone(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key(id), true);
    } catch (_) {}
  }
}

/// Saves the ids of the recipes the user bookmarked, on the device.
class RecipeStore {
  static const String _key = 'saved_recipe_ids';

  static Future<Set<String>> loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? <String>[]).toSet();
  }

  /// Toggles a recipe. Returns true if it is now saved.
  static Future<bool> toggle(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = (prefs.getStringList(_key) ?? <String>[]).toList();
    final nowSaved = !ids.contains(id);
    if (nowSaved) {
      ids.add(id);
    } else {
      ids.remove(id);
    }
    await prefs.setStringList(_key, ids);
    return nowSaved;
  }
}
