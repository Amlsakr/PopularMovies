import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/mappers/paginated_response_mapper.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import 'package:popular_movies/core/domain/repositories/genre_repository.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/repository_guard.dart';
import 'package:popular_movies/core/utils/pagination_helpers.dart';
import 'package:popular_movies/features/favorites/data/mappers/favorite_media_mappers.dart';
import 'package:popular_movies/features/favorites/data/services/favorites_remote_sync.dart';

import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_category.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';
import 'package:popular_movies/features/favorites/data/models/favorite_media_model.dart';
import '../../domain/repositories/home_repository.dart';
import '../data_source/home_local_data_source.dart';
import '../data_source/home_remote_data_source.dart';
import '../mappers/home_mappers.dart';

@LazySingleton(as: HomeRepository)
class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._genreRepository,
    this._networkInfo, [
    this._favoritesRemoteSync,
  ]);

  final HomeRemoteDataSource _remoteDataSource;
  final HomeLocalDataSource _localDataSource;
  final GenreRepository _genreRepository;
  final NetworkInfo _networkInfo;
  final FavoritesRemoteSync? _favoritesRemoteSync;

  @override
  Future<Result<List<Genre>>> getMovieGenres({bool forceRefresh = false}) =>
      _genreRepository.getGenres(
        MediaType.movie,
        forceRefresh: forceRefresh,
      );

  @override
  Future<Result<PaginatedResult<Movie>>> getMovies({
    required MovieCategory category,
    int page = 1,
  }) {
    final safePage = normalizePage(page);
    return guardRemoteCall(
      networkInfo: _networkInfo,
      action: () async {
        final moviesFuture = _remoteDataSource.getMovies(
          category: category,
          page: safePage,
        );
        final genreMapFuture = _genreRepository.resolveGenreMapBestEffort(
          MediaType.movie,
        );

        final response = await moviesFuture;
        final genreMap = await genreMapFuture;

        return response.toEntity((model) => model.toEntity(genreMap: genreMap));
      },
    );
  }

  @override
  Future<Result<PaginatedResult<TvShow>>> getPopularTvShows({int page = 1}) {
    final safePage = normalizePage(page);
    return guardRemoteCall(
      networkInfo: _networkInfo,
      action: () async {
        final response = await _remoteDataSource.getPopularTvShows(
          page: safePage,
        );
        return response.toEntity((model) => model.toEntity());
      },
    );
  }

  @override
  Set<int> getFavoriteMovieIds() => _localDataSource.getFavoriteMovieIds();

  @override
  Set<int> getFavoriteTvShowIds() => _localDataSource.getFavoriteTvShowIds();

  @override
  Stream<void> watchFavoritesChanges() =>
      _localDataSource.watchFavoritesChanges();

  Future<void> _syncFavoriteIdsDiff({
    required MediaType mediaType,
    required Set<int> previousIds,
    required Set<int> nextIds,
    required Future<void> Function(Set<int> ids) saveLocal,
  }) async {
    await saveLocal(nextIds);
    final remoteSync = _favoritesRemoteSync;
    if (remoteSync == null) return;
    try {
      for (final id in nextIds.difference(previousIds)) {
        await remoteSync.syncFavorite(
          mediaType: mediaType,
          mediaId: id,
          favorite: true,
        );
      }
      for (final id in previousIds.difference(nextIds)) {
        await remoteSync.syncFavorite(
          mediaType: mediaType,
          mediaId: id,
          favorite: false,
        );
      }
    } catch (_) {
      await saveLocal(previousIds);
      rethrow;
    }
  }

  Future<void> _removeFavoriteWithRollback({
    required MediaType mediaType,
    required int mediaId,
    required FavoriteMediaModel? previous,
    required Future<void> Function() applyLocal,
    required Future<void> Function(FavoriteMediaModel item) restoreLocal,
  }) async {
    final remoteSync = _favoritesRemoteSync;
    if (remoteSync == null) {
      await applyLocal();
      return;
    }
    await remoteSync.syncWithRollback(
      mediaType: mediaType,
      mediaId: mediaId,
      favorite: false,
      applyLocal: applyLocal,
      rollbackLocal: () async {
        if (previous != null) {
          await restoreLocal(previous);
        }
      },
    );
  }

  @override
  Future<void> saveFavoriteMovieIds(Set<int> movieIds) => _syncFavoriteIdsDiff(
    mediaType: MediaType.movie,
    previousIds: _localDataSource.getFavoriteMovieIds(),
    nextIds: movieIds,
    saveLocal: _localDataSource.saveFavoriteMovieIds,
  );

  @override
  Future<void> saveFavoriteMovie(Movie movie) async {
    final cachedRuntime = _localDataSource.getCachedMovieRuntime(movie.id);
    final model = movie
        .toFavoriteMedia(
          languageCode: _localDataSource.language,
          cachedRuntimeMinutes: cachedRuntime,
        )
        .toModel();
    final remoteSync = _favoritesRemoteSync;
    if (remoteSync == null) {
      await _localDataSource.saveFavoriteMovie(model);
      return;
    }
    await remoteSync.syncWithRollback(
      mediaType: MediaType.movie,
      mediaId: movie.id,
      favorite: true,
      applyLocal: () => _localDataSource.saveFavoriteMovie(model),
      rollbackLocal: () => _localDataSource.removeFavoriteMovie(movie.id),
    );
  }

  @override
  Future<void> removeFavoriteMovie(int movieId) => _removeFavoriteWithRollback(
    mediaType: MediaType.movie,
    mediaId: movieId,
    previous: _localDataSource.getFavoriteMovie(movieId),
    applyLocal: () => _localDataSource.removeFavoriteMovie(movieId),
    restoreLocal: _localDataSource.saveFavoriteMovie,
  );

  @override
  Future<void> saveFavoriteTvShowIds(Set<int> tvShowIds) =>
      _syncFavoriteIdsDiff(
        mediaType: MediaType.tv,
        previousIds: _localDataSource.getFavoriteTvShowIds(),
        nextIds: tvShowIds,
        saveLocal: _localDataSource.saveFavoriteTvShowIds,
      );

  @override
  Future<void> saveFavoriteTvShow(TvShow show) async {
    final cached = _localDataSource.getCachedTvShowMetadata(show.id);
    final genreMap = show.genreIds.isNotEmpty
        ? await _genreRepository.resolveGenreMapBestEffort(MediaType.tv)
        : const <int, Genre>{};
    final genres = <Genre>[
      for (final id in show.genreIds)
        if (genreMap.containsKey(id)) genreMap[id]!,
    ];
    final model = show
        .toFavoriteMedia(
          languageCode: _localDataSource.language,
          genres: genres,
          cachedRuntimeMinutes: cached?.runtimeMinutes,
          cachedSeasonsCount: cached?.seasonsCount,
        )
        .toModel();
    final remoteSync = _favoritesRemoteSync;
    if (remoteSync == null) {
      await _localDataSource.saveFavoriteTvShow(model);
      return;
    }
    await remoteSync.syncWithRollback(
      mediaType: MediaType.tv,
      mediaId: show.id,
      favorite: true,
      applyLocal: () => _localDataSource.saveFavoriteTvShow(model),
      rollbackLocal: () => _localDataSource.removeFavoriteTvShow(show.id),
    );
  }

  @override
  Future<void> removeFavoriteTvShow(int tvShowId) =>
      _removeFavoriteWithRollback(
        mediaType: MediaType.tv,
        mediaId: tvShowId,
        previous: _localDataSource.getFavoriteTvShow(tvShowId),
        applyLocal: () => _localDataSource.removeFavoriteTvShow(tvShowId),
        restoreLocal: _localDataSource.saveFavoriteTvShow,
      );
}
