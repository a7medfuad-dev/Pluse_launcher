import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';

class LauncherSettings extends ChangeNotifier {
  LauncherSettings._(this._prefs);

  static const maxFavorites = 9;
  final SharedPreferences _prefs;

  static Future<LauncherSettings> load() async =>
      LauncherSettings._(await SharedPreferences.getInstance());

  // ── Accent colour ──
  int get accentIndex =>
      (_prefs.getInt('accent') ?? 0).clamp(0, Hud.accents.length - 1);
  Color get accent => Hud.accents[accentIndex];

  Future<void> setAccent(int i) async {
    await _prefs.setInt('accent', i);
    notifyListeners();
  }

  // ── City label on the top bar ──
  String get city => _prefs.getString('city') ?? 'ERBIL';

  // ── Pinned apps on the home screen ──
  List<String> get favorites => _prefs.getStringList('favorites') ?? const [];
  bool isFavorite(String package) => favorites.contains(package);

  /// Returns false when the home screen is already full.
  Future<bool> toggleFavorite(String package) async {
    final list = [...favorites];
    if (list.contains(package)) {
      list.remove(package);
    } else {
      if (list.length >= maxFavorites) return false;
      list.add(package);
    }
    await _prefs.setStringList('favorites', list);
    notifyListeners();
    return true;
  }
}
