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

  String getAppLanguage() => readAppLanguage(_prefs);

  static String readAppLanguage(SharedPreferences prefs) =>
      LanguageType.fromCode(prefs.getString(AppConstants.prefsKeyLang)).code;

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

  String get favoritesOwner => readFavoritesOwner(_prefs);

  Future<void> setFavoritesOwner(String owner) =>
      writeFavoritesOwner(_prefs, owner);

  Set<int> getFavoriteMovieIds() => readFavoriteMovieIds(_prefs);

  Future<void> saveFavoriteMovieIds(Set<int> movieIds) =>
      writeFavoriteMovieIds(_prefs, movieIds);

  Future<void> clearUserScopedData() async {
    final owner = readFavoritesOwner(_prefs);
    if (owner.startsWith(AppConstants.favoritesOwnerAccountPrefix)) {
      await _prefs.remove(
        scopedFavoritesKey(AppConstants.prefsKeyFavoriteMovieIds, owner),
      );
      await _prefs.remove(
        scopedFavoritesKey(AppConstants.prefsKeyFavoriteTvShowIds, owner),
      );
    }
    final removed = await _prefs.remove(AppConstants.prefsKeyFavoritesOwner);
    if (!removed) {
      throw StateError('User preference removal failed');
    }
  }

  static String readFavoritesOwner(SharedPreferences prefs) {
    try {
      final raw = prefs.getString(AppConstants.prefsKeyFavoritesOwner)?.trim();
      if (raw == null || raw.isEmpty) return AppConstants.favoritesOwnerGuest;
      return raw;
    } catch (_) {
      return AppConstants.favoritesOwnerGuest;
    }
  }

  static Future<void> writeFavoritesOwner(
    SharedPreferences prefs,
    String owner,
  ) async {
    final normalized = owner.trim().isEmpty
        ? AppConstants.favoritesOwnerGuest
        : owner.trim();
    await prefs.setString(AppConstants.prefsKeyFavoritesOwner, normalized);
  }

  static String scopedFavoritesKey(String baseKey, String owner) =>
      '${baseKey}_$owner';

  static Set<int> readFavoriteMovieIds(
    SharedPreferences prefs, {
    String? owner,
  }) => _readIntSet(
    prefs,
    scopedFavoritesKey(
      AppConstants.prefsKeyFavoriteMovieIds,
      owner ?? readFavoritesOwner(prefs),
    ),
  );

  static Future<void> writeFavoriteMovieIds(
    SharedPreferences prefs,
    Set<int> movieIds, {
    String? owner,
  }) => _writeIntSet(
    prefs,
    scopedFavoritesKey(
      AppConstants.prefsKeyFavoriteMovieIds,
      owner ?? readFavoritesOwner(prefs),
    ),
    movieIds,
  );

  static Set<int> readFavoriteTvShowIds(
    SharedPreferences prefs, {
    String? owner,
  }) => _readIntSet(
    prefs,
    scopedFavoritesKey(
      AppConstants.prefsKeyFavoriteTvShowIds,
      owner ?? readFavoritesOwner(prefs),
    ),
  );

  static Future<void> writeFavoriteTvShowIds(
    SharedPreferences prefs,
    Set<int> tvShowIds, {
    String? owner,
  }) => _writeIntSet(
    prefs,
    scopedFavoritesKey(
      AppConstants.prefsKeyFavoriteTvShowIds,
      owner ?? readFavoritesOwner(prefs),
    ),
    tvShowIds,
  );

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
