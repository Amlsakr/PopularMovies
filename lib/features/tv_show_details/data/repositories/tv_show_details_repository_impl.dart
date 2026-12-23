import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/repository_guard.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

import '../../domain/entities/tv_show_details.dart';
import '../../domain/repositories/tv_show_details_repository.dart';
import '../datasource/tv_show_details_local_data_source.dart';
import '../datasource/tv_show_details_remote_data_source.dart';
import '../mappers/tv_show_details_mappers.dart';

class _CachedTvShowDetailsEntry {
  const _CachedTvShowDetailsEntry({
    required this.details,
    required this.cachedAt,
  });

  final TvShowDetails details;
  final DateTime cachedAt;
}

@LazySingleton(as: TvShowDetailsRepository)
class TvShowDetailsRepositoryImpl implements TvShowDetailsRepository {
  TvShowDetailsRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._networkInfo,
  ) : _clock = DateTime.now;

  @visibleForTesting
  TvShowDetailsRepositoryImpl.withClock(
    this._remoteDataSource,
    this._localDataSource,
    this._networkInfo,
    this._clock,
  );

  final TvShowDetailsRemoteDataSource _remoteDataSource;
  final TvShowDetailsLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;
  final DateTime Function() _clock;

  final LinkedHashMap<int, _CachedTvShowDetailsEntry> _memoryCache =
      LinkedHashMap<int, _CachedTvShowDetailsEntry>();

  bool _isFresh(DateTime? cachedAt, DateTime now) {
    if (cachedAt == null) return false;
    final age = now.difference(cachedAt);
    return !age.isNegative && age <= AppConstants.tvShowDetailsCacheTtl;
  }

  void _putMemoryCache(int tvId, TvShowDetails details, DateTime cachedAt) {
    _memoryCache.remove(tvId);
    _memoryCache[tvId] = _CachedTvShowDetailsEntry(
      details: details,
      cachedAt: cachedAt,
    );
    while (_memoryCache.length >
        AppConstants.tvShowDetailsMemoryCacheMaxEntries) {
      _memoryCache.remove(_memoryCache.keys.first);
    }
  }

  @visibleForTesting
  int get memoryCacheSize => _memoryCache.length;

  @override
  Future<Result<TvShowDetails>> getTvShowDetails(
    int tvId, {
    bool forceRefresh = false,
  }) async {
    final now = _clock();
    TvShowDetails? staleFallback;

    if (!forceRefresh) {
      final memoryEntry = _memoryCache[tvId];
      if (memoryEntry != null) {
        if (_isFresh(memoryEntry.cachedAt, now)) {
          _putMemoryCache(tvId, memoryEntry.details, memoryEntry.cachedAt);
          return Result.success(memoryEntry.details);
        }
        staleFallback = memoryEntry.details;
      }

      final localModel = _localDataSource.getCachedTvShowDetails(tvId);
      if (localModel != null) {
        final localTimestamp = _localDataSource.getCachedTvShowDetailsTimestamp(
          tvId,
        );
        final entity = localModel.toEntity();
        if (_isFresh(localTimestamp, now)) {
          _putMemoryCache(tvId, entity, localTimestamp!);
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
        final remoteModel = await _remoteDataSource.getTvShowDetails(tvId);
        final fetchedAt = _clock();
        await _localDataSource.cacheTvShowDetails(
          tvId,
          remoteModel,
          cachedAt: fetchedAt,
        );
        final entity = remoteModel.toEntity();
        _putMemoryCache(tvId, entity, fetchedAt);
        return entity;
      },
    );
  }

  @override
  Set<int> getFavoriteTvShowIds() => _localDataSource.getFavoriteTvShowIds();

  @override
  Future<void> saveFavoriteTvShowIds(Set<int> tvShowIds) =>
      _localDataSource.saveFavoriteTvShowIds(tvShowIds);

  @override
  Set<int> getWatchlistTvShowIds() => _localDataSource.getWatchlistTvShowIds();

  @override
  Future<void> saveWatchlistTvShowIds(Set<int> tvShowIds) =>
      _localDataSource.saveWatchlistTvShowIds(tvShowIds);
}
