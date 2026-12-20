import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/genre_model.dart';

abstract interface class HomeLocalDataSource {
  List<GenreModel> getCachedGenres();
  Future<void> cacheGenres(List<GenreModel> genres);
  Future<void> clearCachedGenres();
  Set<int> getFavoriteMovieIds();
  Future<void> saveFavoriteMovieIds(Set<int> movieIds);
}

@LazySingleton(as: HomeLocalDataSource)
class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  const HomeLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  List<GenreModel> getCachedGenres() {
    final raw = _prefs.getString(AppConstants.prefsKeyMovieGenres);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => GenreModel.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> cacheGenres(List<GenreModel> genres) async {
    final encoded = jsonEncode(genres.map((g) => g.toJson()).toList());
    await _prefs.setString(AppConstants.prefsKeyMovieGenres, encoded);
  }

  @override
  Future<void> clearCachedGenres() async {
    await _prefs.remove(AppConstants.prefsKeyMovieGenres);
  }

  @override
  Set<int> getFavoriteMovieIds() {
    final raw = _prefs.getStringList(AppConstants.prefsKeyFavoriteMovieIds);
    if (raw == null || raw.isEmpty) return const {};

    final ids = <int>{};
    for (final value in raw) {
      final parsed = int.tryParse(value);
      if (parsed != null) ids.add(parsed);
    }
    return Set<int>.unmodifiable(ids);
  }

  @override
  Future<void> saveFavoriteMovieIds(Set<int> movieIds) async {
    final encoded = movieIds.map((id) => id.toString()).toList(growable: false);
    await _prefs.setStringList(AppConstants.prefsKeyFavoriteMovieIds, encoded);
  }
}
