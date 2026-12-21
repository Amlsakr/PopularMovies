import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/movie_details_model.dart';

abstract interface class MovieDetailsLocalDataSource {
  MovieDetailsModel? getCachedMovieDetails(int movieId);
  DateTime? getCachedMovieDetailsTimestamp(int movieId);
  Future<void> cacheMovieDetails(
    int movieId,
    MovieDetailsModel details, {
    DateTime? cachedAt,
  });
  Set<int> getFavoriteMovieIds();
  Future<void> saveFavoriteMovieIds(Set<int> movieIds);
}

@LazySingleton(as: MovieDetailsLocalDataSource)
class MovieDetailsLocalDataSourceImpl implements MovieDetailsLocalDataSource {
  const MovieDetailsLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  String _detailsKey(int movieId) =>
      '${AppConstants.prefsKeyMovieDetailsPrefix}$movieId';

  String _timestampKey(int movieId) =>
      '${_detailsKey(movieId)}${AppConstants.prefsKeyMovieDetailsTimestampSuffix}';

  @override
  MovieDetailsModel? getCachedMovieDetails(int movieId) {
    try {
      final raw = _prefs.getString(_detailsKey(movieId));
      if (raw == null || raw.isEmpty) return null;

      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return MovieDetailsModel.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  DateTime? getCachedMovieDetailsTimestamp(int movieId) {
    try {
      final millis = _prefs.getInt(_timestampKey(movieId));
      if (millis == null || millis <= 0) return null;
      return DateTime.fromMillisecondsSinceEpoch(millis);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheMovieDetails(
    int movieId,
    MovieDetailsModel details, {
    DateTime? cachedAt,
  }) async {
    final encoded = jsonEncode(details.toJson());
    final timestamp = (cachedAt ?? DateTime.now()).millisecondsSinceEpoch;
    await _prefs.setString(_detailsKey(movieId), encoded);
    await _prefs.setInt(_timestampKey(movieId), timestamp);
  }

  @override
  Set<int> getFavoriteMovieIds() => AppPreferences.readFavoriteMovieIds(_prefs);

  @override
  Future<void> saveFavoriteMovieIds(Set<int> movieIds) =>
      AppPreferences.writeFavoriteMovieIds(_prefs, movieIds);
}
