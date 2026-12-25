import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/cache/lru_ttl_cache.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/repository_guard.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

import '../../domain/entities/tv_show_details.dart';
import '../../domain/repositories/tv_show_details_repository.dart';
import '../datasource/tv_show_details_local_data_source.dart';
import '../datasource/tv_show_details_remote_data_source.dart';
import '../mappers/tv_show_details_mappers.dart';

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

  final LruTtlCache<int, TvShowDetails> _memoryCache =
      LruTtlCache<int, TvShowDetails>(
        maxEntries: AppConstants.tvShowDetailsMemoryCacheMaxEntries,
        ttl: AppConstants.tvShowDetailsCacheTtl,
      );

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
      final memoryEntry = _memoryCache.getEntry(tvId);
      if (memoryEntry != null) {
        if (_memoryCache.isFresh(memoryEntry.cachedAt, now)) {
          _memoryCache.put(tvId, memoryEntry.value, memoryEntry.cachedAt);
          return Result.success(memoryEntry.value);
        }
        staleFallback = memoryEntry.value;
      }

      final localModel = _localDataSource.getCachedTvShowDetails(tvId);
      if (localModel != null) {
        final localTimestamp = _localDataSource.getCachedTvShowDetailsTimestamp(
          tvId,
        );
        final entity = localModel.toEntity();
        if (_memoryCache.isFresh(localTimestamp, now)) {
          _memoryCache.put(tvId, entity, localTimestamp!);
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
        _memoryCache.put(tvId, entity, fetchedAt);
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
