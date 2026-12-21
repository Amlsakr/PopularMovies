import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

@lazySingleton
class AppPreferences {
  final SharedPreferences _prefs;
  AppPreferences(this._prefs);

  ThemeMode getThemeMode() {
    try {
      final saved = _prefs.getString(AppConstants.prefsKeyThemeMode);
      return ThemeMode.values.firstWhere(
        (e) => e.name == saved,
        orElse: () => ThemeMode.system,
      );
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async =>
      _prefs.setString(AppConstants.prefsKeyThemeMode, mode.name);

  Set<int> getFavoriteMovieIds() => readFavoriteMovieIds(_prefs);

  Future<void> saveFavoriteMovieIds(Set<int> movieIds) =>
      writeFavoriteMovieIds(_prefs, movieIds);

  static Set<int> readFavoriteMovieIds(SharedPreferences prefs) {
    try {
      final raw = prefs.getStringList(AppConstants.prefsKeyFavoriteMovieIds);
      if (raw == null || raw.isEmpty) return const {};

      final ids = <int>{};
      for (final value in raw) {
        final parsed = int.tryParse(value);
        if (parsed != null) ids.add(parsed);
      }
      return Set<int>.unmodifiable(ids);
    } catch (_) {
      return const {};
    }
  }

  static Future<void> writeFavoriteMovieIds(
    SharedPreferences prefs,
    Set<int> movieIds,
  ) async {
    final encoded = movieIds.map((id) => id.toString()).toList(growable: false);
    await prefs.setStringList(AppConstants.prefsKeyFavoriteMovieIds, encoded);
  }
}
