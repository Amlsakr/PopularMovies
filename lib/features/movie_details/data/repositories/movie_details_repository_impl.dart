import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/repository_guard.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

import '../../domain/entities/movie_details.dart';
import '../../domain/repositories/movie_details_repository.dart';
import '../datasource/movie_details_local_data_source.dart';
import '../datasource/movie_details_remote_data_source.dart';
import '../mappers/movie_details_mappers.dart';

class _CachedMovieDetailsEntry {
  const _CachedMovieDetailsEntry({
    required this.details,
    required this.cachedAt,
  });

  final MovieDetails details;
  final DateTime cachedAt;
}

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

  final LinkedHashMap<int, _CachedMovieDetailsEntry> _memoryCache =
      LinkedHashMap<int, _CachedMovieDetailsEntry>();

  bool _isFresh(DateTime? cachedAt, DateTime now) {
    if (cachedAt == null) return false;
    final age = now.difference(cachedAt);
    return !age.isNegative && age <= AppConstants.movieDetailsCacheTtl;
  }

  void _putMemoryCache(int movieId, MovieDetails details, DateTime cachedAt) {
    _memoryCache.remove(movieId);
    _memoryCache[movieId] = _CachedMovieDetailsEntry(
      details: details,
      cachedAt: cachedAt,
    );
    while (_memoryCache.length >
        AppConstants.movieDetailsMemoryCacheMaxEntries) {
      _memoryCache.remove(_memoryCache.keys.first);
    }
  }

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
      final memoryEntry = _memoryCache[movieId];
      if (memoryEntry != null) {
        if (_isFresh(memoryEntry.cachedAt, now)) {
          _putMemoryCache(movieId, memoryEntry.details, memoryEntry.cachedAt);
          return Result.success(memoryEntry.details);
        }
        staleFallback = memoryEntry.details;
      }

      final localModel = _localDataSource.getCachedMovieDetails(movieId);
      if (localModel != null) {
        final localTimestamp = _localDataSource.getCachedMovieDetailsTimestamp(
          movieId,
        );
        final entity = localModel.toEntity();
        if (_isFresh(localTimestamp, now)) {
          _putMemoryCache(movieId, entity, localTimestamp!);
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
        _putMemoryCache(movieId, entity, fetchedAt);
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
