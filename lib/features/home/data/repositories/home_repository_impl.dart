import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/interceptors/dio_exception_mapper.dart';
import 'package:popular_movies/core/network/network_info.dart';

import '../../domain/entities/genre.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_category.dart';
import '../../domain/entities/paginated_result.dart';
import '../../domain/entities/tv_show.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasource/home_local_data_source.dart';
import '../datasource/home_remote_data_source.dart';
import '../mappers/home_mappers.dart';

@LazySingleton(as: HomeRepository)
class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._networkInfo,
  );

  final HomeRemoteDataSource _remoteDataSource;
  final HomeLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  List<Genre>? _cachedGenres;
  Map<int, Genre>? _cachedGenreMap;

  @override
  Future<Result<List<Genre>>> getMovieGenres({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final memoryGenres = _cachedGenres;
      if (memoryGenres != null && memoryGenres.isNotEmpty) {
        return Result.success(memoryGenres);
      }

      final localModels = _localDataSource.getCachedGenres();
      if (localModels.isNotEmpty) {
        final entities = localModels
            .map((model) => model.toEntity())
            .toList(growable: false);
        _updateGenreCache(entities);
        return Result.success(entities);
      }
    }

    return _guard(() async {
      final remoteModels = await _remoteDataSource.getMovieGenres();
      await _localDataSource.cacheGenres(remoteModels);
      final entities = remoteModels
          .map((model) => model.toEntity())
          .toList(growable: false);
      _updateGenreCache(entities);
      return entities;
    });
  }

  @override
  Future<Result<PaginatedResult<Movie>>> getMovies({
    required MovieCategory category,
    int page = 1,
  }) {
    final safePage = page < 1 ? 1 : page;
    return _guard(() async {
      final moviesFuture = _remoteDataSource.getMovies(
        category: category,
        page: safePage,
      );
      final genreMapFuture = _resolveGenreMapBestEffort();

      final response = await moviesFuture;
      final genreMap = await genreMapFuture;

      return response.toEntity(
        (model) => model.toEntity(genreMap: genreMap),
      );
    });
  }

  @override
  Future<Result<PaginatedResult<TvShow>>> getPopularTvShows({int page = 1}) {
    final safePage = page < 1 ? 1 : page;
    return _guard(() async {
      final response = await _remoteDataSource.getPopularTvShows(
        page: safePage,
      );
      return response.toEntity((model) => model.toEntity());
    });
  }

  @override
  Set<int> getFavoriteMovieIds() => _localDataSource.getFavoriteMovieIds();

  @override
  Future<void> saveFavoriteMovieIds(Set<int> movieIds) =>
      _localDataSource.saveFavoriteMovieIds(movieIds);

  Future<Map<int, Genre>> _resolveGenreMapBestEffort() async {
    final cached = _cachedGenreMap;
    if (cached != null && cached.isNotEmpty) return cached;

    final result = await getMovieGenres();
    return result.when(
      success: (_) => _cachedGenreMap ?? const {},
      error: (_) => const {},
    );
  }

  void _updateGenreCache(List<Genre> genres) {
    final immutableGenres = List<Genre>.unmodifiable(genres);
    _cachedGenres = immutableGenres;
    _cachedGenreMap = Map<int, Genre>.unmodifiable({
      for (final genre in immutableGenres) genre.id: genre,
    });
  }

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    if (!await _networkInfo.isConnected) {
      return const Result.error(NetworkFailure());
    }

    try {
      final data = await action();
      return Result.success(data);
    } on DioException catch (e) {
      final failure = e.error is Failure ? e.error! as Failure : e.toFailure();
      return Result.error(failure);
    } on Failure catch (failure) {
      return Result.error(failure);
    } catch (e) {
      return Result.error(UnknownFailure(e.toString()));
    }
  }
}
