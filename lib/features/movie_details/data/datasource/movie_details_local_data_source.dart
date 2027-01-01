import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/datasource/media_details_local_data_source_base.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/features/favorites/data/models/favorite_media_model.dart';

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
class MovieDetailsLocalDataSourceImpl
    extends MediaDetailsLocalDataSourceBase<MovieDetailsModel>
    implements MovieDetailsLocalDataSource {
  MovieDetailsLocalDataSourceImpl(
    super.prefs,
    super.favoritesLocalDataSource,
  ) : super(
        mediaType: MediaType.movie,
        keyPrefix: AppConstants.prefsKeyMovieDetailsPrefix,
        timestampSuffix: AppConstants.prefsKeyMovieDetailsTimestampSuffix,
        fromJson: MovieDetailsModel.fromJson,
        toJson: (value) => value.toJson(),
      );

  @override
  MovieDetailsModel? getCachedMovieDetails(int movieId) =>
      getCachedDetails(movieId);

  @override
  DateTime? getCachedMovieDetailsTimestamp(int movieId) =>
      getCachedDetailsTimestamp(movieId);

  @override
  Future<void> cacheMovieDetails(
    int movieId,
    MovieDetailsModel details, {
    DateTime? cachedAt,
  }) => cacheDetails(movieId, details, cachedAt: cachedAt);

  @override
  Set<int> getFavoriteMovieIds() => getFavoriteIds();

  @override
  Future<void> saveFavoriteMovieIds(Set<int> movieIds) =>
      saveFavoriteIds(movieIds);

  @override
  Future<void> saveFavoriteMovie(FavoriteMediaModel item) => saveFavorite(item);

  @override
  FavoriteMediaModel? getFavoriteMovie(int movieId) => getFavorite(movieId);

  @override
  Future<void> removeFavoriteMovie(int movieId) => removeFavorite(movieId);
}
