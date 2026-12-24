import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/json_timestamp_cache.dart';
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
  MovieDetailsLocalDataSourceImpl(this._prefs)
    : _cache = JsonTimestampCache<MovieDetailsModel>(
        prefs: _prefs,
        keyPrefix: AppConstants.prefsKeyMovieDetailsPrefix,
        timestampSuffix: AppConstants.prefsKeyMovieDetailsTimestampSuffix,
        fromJson: MovieDetailsModel.fromJson,
        toJson: (value) => value.toJson(),
      );

  final SharedPreferences _prefs;
  final JsonTimestampCache<MovieDetailsModel> _cache;

  @override
  MovieDetailsModel? getCachedMovieDetails(int movieId) => _cache.read(movieId);

  @override
  DateTime? getCachedMovieDetailsTimestamp(int movieId) =>
      _cache.readTimestamp(movieId);

  @override
  Future<void> cacheMovieDetails(
    int movieId,
    MovieDetailsModel details, {
    DateTime? cachedAt,
  }) => _cache.write(movieId, details, cachedAt: cachedAt);

  @override
  Set<int> getFavoriteMovieIds() => AppPreferences.readFavoriteMovieIds(_prefs);

  @override
  Future<void> saveFavoriteMovieIds(Set<int> movieIds) =>
      AppPreferences.writeFavoriteMovieIds(_prefs, movieIds);
}
