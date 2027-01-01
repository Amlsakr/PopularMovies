import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/features/favorites/data/datasource/favorites_local_data_source.dart';
import 'package:popular_movies/features/favorites/data/models/favorite_media_model.dart';

abstract interface class HomeLocalDataSource {
  String get language;
  Set<int> getFavoriteMovieIds();
  Set<int> getFavoriteTvShowIds();
  Stream<void> watchFavoritesChanges();
  Future<void> saveFavoriteMovieIds(Set<int> movieIds);
  Future<void> saveFavoriteMovie(FavoriteMediaModel item);
  FavoriteMediaModel? getFavoriteMovie(int movieId);
  Future<void> removeFavoriteMovie(int movieId);
  int? getCachedMovieRuntime(int movieId);
  Future<void> saveFavoriteTvShowIds(Set<int> tvShowIds);
  Future<void> saveFavoriteTvShow(FavoriteMediaModel item);
  FavoriteMediaModel? getFavoriteTvShow(int tvShowId);
  Future<void> removeFavoriteTvShow(int tvShowId);
  ({int? runtimeMinutes, int? seasonsCount})? getCachedTvShowMetadata(
    int tvShowId,
  );
}

@LazySingleton(as: HomeLocalDataSource)
class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  const HomeLocalDataSourceImpl(this._favoritesLocalDataSource);

  final FavoritesLocalDataSource _favoritesLocalDataSource;

  @override
  String get language => _favoritesLocalDataSource.language;

  @override
  Set<int> getFavoriteMovieIds() =>
      _favoritesLocalDataSource.getFavoriteIds(MediaType.movie);

  @override
  Set<int> getFavoriteTvShowIds() =>
      _favoritesLocalDataSource.getFavoriteIds(MediaType.tv);

  @override
  Stream<void> watchFavoritesChanges() =>
      _favoritesLocalDataSource.watchChanges();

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

  @override
  int? getCachedMovieRuntime(int movieId) => _favoritesLocalDataSource
      .getCachedDetailsMetadata(mediaType: MediaType.movie, id: movieId)
      ?.runtimeMinutes;

  @override
  Future<void> saveFavoriteTvShowIds(Set<int> tvShowIds) =>
      _favoritesLocalDataSource.syncFavoriteIds(MediaType.tv, tvShowIds);

  @override
  Future<void> saveFavoriteTvShow(FavoriteMediaModel item) =>
      _favoritesLocalDataSource.saveFavorite(item);

  @override
  FavoriteMediaModel? getFavoriteTvShow(int tvShowId) =>
      _favoritesLocalDataSource.getFavorite(MediaType.tv, tvShowId);

  @override
  Future<void> removeFavoriteTvShow(int tvShowId) =>
      _favoritesLocalDataSource.removeFavorite(MediaType.tv, tvShowId);

  @override
  ({int? runtimeMinutes, int? seasonsCount})? getCachedTvShowMetadata(
    int tvShowId,
  ) => _favoritesLocalDataSource.getCachedDetailsMetadata(
    mediaType: MediaType.tv,
    id: tvShowId,
  );
}
