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
import '../../domain/entities/tv_show.dart';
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
  Stream<void> watchFavoritesChanges() =>
      _localDataSource.watchFavoritesChanges();

  @override
  Future<void> saveFavoriteMovieIds(Set<int> movieIds) =>
      _localDataSource.saveFavoriteMovieIds(movieIds);

  @override
  Future<void> saveFavoriteMovie(Movie movie) async {
    final cachedRuntime = _localDataSource.getCachedMovieRuntime(movie.id);
    final model = movie
        .toFavoriteMedia(
          languageCode: _localDataSource.language,
          cachedRuntimeMinutes: cachedRuntime,
        )
        .toModel();
    await _localDataSource.saveFavoriteMovie(model);
    try {
      await _favoritesRemoteSync?.syncFavorite(
        mediaType: MediaType.movie,
        mediaId: movie.id,
        favorite: true,
      );
    } catch (_) {
      await _localDataSource.removeFavoriteMovie(movie.id);
      rethrow;
    }
  }

  @override
  Future<void> removeFavoriteMovie(int movieId) async {
    final previous = _localDataSource.getFavoriteMovie(movieId);
    await _localDataSource.removeFavoriteMovie(movieId);
    try {
      await _favoritesRemoteSync?.syncFavorite(
        mediaType: MediaType.movie,
        mediaId: movieId,
        favorite: false,
      );
    } catch (_) {
      if (previous != null) {
        await _localDataSource.saveFavoriteMovie(previous);
      }
      rethrow;
    }
  }
}
