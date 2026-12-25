import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/cache/lru_ttl_cache.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/repository_guard.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

import '../../domain/entities/movie_details.dart';
import '../../domain/repositories/movie_details_repository.dart';
import '../datasource/movie_details_local_data_source.dart';
import '../datasource/movie_details_remote_data_source.dart';
import '../mappers/movie_details_mappers.dart';

@LazySingleton(as: MovieDetailsRepository)
class MovieDetailsRepositoryImpl implements MovieDetailsRepository {
  MovieDetailsRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._networkInfo,
  ) : _clock = DateTime.now;

  @visibleForTesting
  MovieDetailsRepositoryImpl.withClock(
    this._remoteDataSource,
    this._localDataSource,
    this._networkInfo,
    this._clock,
  );

  final MovieDetailsRemoteDataSource _remoteDataSource;
  final MovieDetailsLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;
  final DateTime Function() _clock;

  final LruTtlCache<int, MovieDetails> _memoryCache =
      LruTtlCache<int, MovieDetails>(
        maxEntries: AppConstants.movieDetailsMemoryCacheMaxEntries,
        ttl: AppConstants.movieDetailsCacheTtl,
      );

  @visibleForTesting
  int get memoryCacheSize => _memoryCache.length;

  @override
  Future<Result<MovieDetails>> getMovieDetails(
    int movieId, {
    bool forceRefresh = false,
  }) async {
    final now = _clock();
    MovieDetails? staleFallback;

    if (!forceRefresh) {
      final memoryEntry = _memoryCache.getEntry(movieId);
      if (memoryEntry != null) {
        if (_memoryCache.isFresh(memoryEntry.cachedAt, now)) {
          _memoryCache.put(movieId, memoryEntry.value, memoryEntry.cachedAt);
          return Result.success(memoryEntry.value);
        }
        staleFallback = memoryEntry.value;
      }

      final localModel = _localDataSource.getCachedMovieDetails(movieId);
      if (localModel != null) {
        final localTimestamp = _localDataSource.getCachedMovieDetailsTimestamp(
          movieId,
        );
        final entity = localModel.toEntity();
        if (_memoryCache.isFresh(localTimestamp, now)) {
          _memoryCache.put(movieId, entity, localTimestamp!);
          return Result.success(entity);
        }
        staleFallback = entity;
      }

      if (staleFallback != null && !await _networkInfo.isConnected) {
        return Result.success(staleFallback);
      }
    }

    return guardRemoteCall(
      networkInfo: _networkInfo,
      action: () async {
        final remoteModel = await _remoteDataSource.getMovieDetails(movieId);
        final fetchedAt = _clock();
        await _localDataSource.cacheMovieDetails(
          movieId,
          remoteModel,
          cachedAt: fetchedAt,
        );
        final entity = remoteModel.toEntity();
        _memoryCache.put(movieId, entity, fetchedAt);
        return entity;
      },
    );
  }

  @override
  Set<int> getFavoriteMovieIds() => _localDataSource.getFavoriteMovieIds();

  @override
  Future<void> saveFavoriteMovieIds(Set<int> movieIds) =>
      _localDataSource.saveFavoriteMovieIds(movieIds);
}
