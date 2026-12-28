import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/json_timestamp_cache.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/features/favorites/data/datasource/favorites_local_data_source.dart';
import 'package:popular_movies/features/favorites/data/models/favorite_media_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/movie_details_model.dart';

abstract interface class MovieDetailsLocalDataSource {
  String get language;
  MovieDetailsModel? getCachedMovieDetails(int movieId);
  DateTime? getCachedMovieDetailsTimestamp(int movieId);
  Future<void> cacheMovieDetails(
    int movieId,
    MovieDetailsModel details, {
    DateTime? cachedAt,
  });
  Set<int> getFavoriteMovieIds();
  Future<void> saveFavoriteMovieIds(Set<int> movieIds);
  Future<void> saveFavoriteMovie(FavoriteMediaModel item);
  FavoriteMediaModel? getFavoriteMovie(int movieId);
  Future<void> removeFavoriteMovie(int movieId);
}

@LazySingleton(as: MovieDetailsLocalDataSource)
class MovieDetailsLocalDataSourceImpl implements MovieDetailsLocalDataSource {
  MovieDetailsLocalDataSourceImpl(
    this._prefs,
    this._favoritesLocalDataSource,
  );

  final SharedPreferences _prefs;
  final FavoritesLocalDataSource _favoritesLocalDataSource;

  @override
  String get language => AppPreferences(_prefs).getAppLanguage();

  JsonTimestampCache<MovieDetailsModel> get _cache =>
      JsonTimestampCache<MovieDetailsModel>(
        prefs: _prefs,
        keyPrefix: '${AppConstants.prefsKeyMovieDetailsPrefix}${language}_',
        timestampSuffix: AppConstants.prefsKeyMovieDetailsTimestampSuffix,
        fromJson: MovieDetailsModel.fromJson,
        toJson: (value) => value.toJson(),
      );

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
  Set<int> getFavoriteMovieIds() =>
      _favoritesLocalDataSource.getFavoriteIds(MediaType.movie);

  @override
  Future<void> saveFavoriteMovieIds(Set<int> movieIds) =>
      _favoritesLocalDataSource.syncFavoriteIds(MediaType.movie, movieIds);

  @override
  Future<void> saveFavoriteMovie(FavoriteMediaModel item) =>
      _favoritesLocalDataSource.saveFavorite(item);

  @override
  FavoriteMediaModel? getFavoriteMovie(int movieId) =>
      _favoritesLocalDataSource.getFavorite(MediaType.movie, movieId);

  @override
  Future<void> removeFavoriteMovie(int movieId) =>
      _favoritesLocalDataSource.removeFavorite(MediaType.movie, movieId);
}
