import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../resources/language_manager.dart';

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

  LanguageType get currentLanguageType =>
      LanguageType.fromCode(_prefs.getString(AppConstants.prefsKeyLang));

  String getAppLanguage() => currentLanguageType.code;

  Future<void> changeAppLanguage(LanguageType type) async {
    if (!await _prefs.setString(AppConstants.prefsKeyLang, type.code)) {
      throw StateError('Language save failed');
    }
  }

  bool get cleanupPending =>
      _prefs.getBool(AppConstants.prefsKeyCleanupPending) ?? false;
  Future<void> markCleanupPending(bool pending) async {
    if (!await _prefs.setBool(AppConstants.prefsKeyCleanupPending, pending)) {
      throw StateError('Cleanup marker write failed');
    }
  }

  Locale getLocale() => currentLanguageType.locale;

  Set<int> getFavoriteMovieIds() => readFavoriteMovieIds(_prefs);

  Future<void> saveFavoriteMovieIds(Set<int> movieIds) =>
      writeFavoriteMovieIds(_prefs, movieIds);

  Future<void> clearUserScopedData() async {
    final results = await Future.wait([
      for (final key in [
        AppConstants.prefsKeyFavoriteMovieIds,
        AppConstants.prefsKeyFavoriteTvShowIds,
        AppConstants.prefsKeyWatchlistTvShowIds,
      ])
        Future.sync(() => _prefs.remove(key)),
    ]);
    if (results.contains(false)) {
      throw StateError('User preference removal failed');
    }
  }

  static Set<int> readFavoriteMovieIds(SharedPreferences prefs) =>
      _readIntSet(prefs, AppConstants.prefsKeyFavoriteMovieIds);

  static Future<void> writeFavoriteMovieIds(
    SharedPreferences prefs,
    Set<int> movieIds,
  ) => _writeIntSet(prefs, AppConstants.prefsKeyFavoriteMovieIds, movieIds);

  static Set<int> readFavoriteTvShowIds(SharedPreferences prefs) =>
      _readIntSet(prefs, AppConstants.prefsKeyFavoriteTvShowIds);

  static Future<void> writeFavoriteTvShowIds(
    SharedPreferences prefs,
    Set<int> tvShowIds,
  ) => _writeIntSet(prefs, AppConstants.prefsKeyFavoriteTvShowIds, tvShowIds);

  static Set<int> readWatchlistTvShowIds(SharedPreferences prefs) =>
      _readIntSet(prefs, AppConstants.prefsKeyWatchlistTvShowIds);

  static Future<void> writeWatchlistTvShowIds(
    SharedPreferences prefs,
    Set<int> tvShowIds,
  ) => _writeIntSet(prefs, AppConstants.prefsKeyWatchlistTvShowIds, tvShowIds);

  static Set<int> _readIntSet(SharedPreferences prefs, String key) {
    try {
      if (prefs.getBool(AppConstants.prefsKeyCleanupPending) == true) {
        return const {};
      }
      final raw = prefs.getStringList(key);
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

  static Future<void> _writeIntSet(
    SharedPreferences prefs,
    String key,
    Set<int> ids,
  ) async {
    final encoded = ids.map((id) => id.toString()).toList(growable: false);
    await prefs.setStringList(key, encoded);
  }
}
