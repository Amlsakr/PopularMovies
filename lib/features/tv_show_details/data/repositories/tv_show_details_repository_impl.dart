import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/repositories/cached_media_details_loader.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

import '../../domain/entities/tv_show_details.dart';
import '../../domain/repositories/tv_show_details_repository.dart';
import '../datasource/tv_show_details_local_data_source.dart';
import '../datasource/tv_show_details_remote_data_source.dart';
import '../mappers/tv_show_details_mappers.dart';
import '../models/tv_show_details_model.dart';

@LazySingleton(as: TvShowDetailsRepository)
class TvShowDetailsRepositoryImpl implements TvShowDetailsRepository {
  TvShowDetailsRepositoryImpl(
    TvShowDetailsRemoteDataSource remoteDataSource,
    TvShowDetailsLocalDataSource localDataSource,
    NetworkInfo networkInfo,
  ) : this.withClock(
        remoteDataSource,
        localDataSource,
        networkInfo,
        DateTime.now,
      );

  @visibleForTesting
  TvShowDetailsRepositoryImpl.withClock(
    this._remoteDataSource,
    this._localDataSource,
    NetworkInfo networkInfo,
    DateTime Function() clock,
  ) : _loader = CachedMediaDetailsLoader<TvShowDetailsModel, TvShowDetails>(
        networkInfo: networkInfo,
        clock: clock,
        maxMemoryEntries: AppConstants.tvShowDetailsMemoryCacheMaxEntries,
        ttl: AppConstants.tvShowDetailsCacheTtl,
      );

  final TvShowDetailsRemoteDataSource _remoteDataSource;
  final TvShowDetailsLocalDataSource _localDataSource;
  final CachedMediaDetailsLoader<TvShowDetailsModel, TvShowDetails> _loader;

  @visibleForTesting
  int get memoryCacheSize => _loader.memoryCacheSize;

  @override
  Future<Result<TvShowDetails>> getTvShowDetails(
    int tvId, {
    bool forceRefresh = false,
  }) => _loader.load(
    id: tvId,
    forceRefresh: forceRefresh,
    getLanguage: () => _localDataSource.language,
    readLocal: _localDataSource.getCachedTvShowDetails,
    readLocalTimestamp: _localDataSource.getCachedTvShowDetailsTimestamp,
    writeLocal: _localDataSource.cacheTvShowDetails,
    fetchRemote: _remoteDataSource.getTvShowDetails,
    toEntity: (model) => model.toEntity(),
  );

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
