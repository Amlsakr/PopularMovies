import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/repositories/cached_media_details_loader.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/features/favorites/data/mappers/favorite_media_mappers.dart';
import 'package:popular_movies/features/favorites/data/services/favorites_remote_sync.dart';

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
    NetworkInfo networkInfo, [
    FavoritesRemoteSync? favoritesRemoteSync,
  ]) : this.withClock(
        remoteDataSource,
        localDataSource,
        networkInfo,
        DateTime.now,
        favoritesRemoteSync,
      );

  @visibleForTesting
  TvShowDetailsRepositoryImpl.withClock(
    this._remoteDataSource,
    this._localDataSource,
    NetworkInfo networkInfo,
    DateTime Function() clock, [
    this._favoritesRemoteSync,
  ]) : _loader = CachedMediaDetailsLoader<TvShowDetailsModel, TvShowDetails>(
        networkInfo: networkInfo,
        clock: clock,
        maxMemoryEntries: AppConstants.tvShowDetailsMemoryCacheMaxEntries,
        ttl: AppConstants.tvShowDetailsCacheTtl,
      );

  final TvShowDetailsRemoteDataSource _remoteDataSource;
  final TvShowDetailsLocalDataSource _localDataSource;
  final CachedMediaDetailsLoader<TvShowDetailsModel, TvShowDetails> _loader;
  final FavoritesRemoteSync? _favoritesRemoteSync;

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
  Future<void> saveFavoriteTvShowIds(Set<int> tvShowIds) async {
    final previousIds = _localDataSource.getFavoriteTvShowIds();
    await _localDataSource.saveFavoriteTvShowIds(tvShowIds);
    final remoteSync = _favoritesRemoteSync;
    if (remoteSync == null) return;
    try {
      for (final id in tvShowIds.difference(previousIds)) {
        await remoteSync.syncFavorite(
          mediaType: MediaType.tv,
          mediaId: id,
          favorite: true,
        );
      }
      for (final id in previousIds.difference(tvShowIds)) {
        await remoteSync.syncFavorite(
          mediaType: MediaType.tv,
          mediaId: id,
          favorite: false,
        );
      }
    } catch (_) {
      await _localDataSource.saveFavoriteTvShowIds(previousIds);
      rethrow;
    }
  }

  @override
  Future<void> saveFavoriteTvShow(TvShowDetails details) async {
    final model = details
        .toFavoriteMedia(languageCode: _localDataSource.language)
        .toModel();
    final remoteSync = _favoritesRemoteSync;
    if (remoteSync == null) {
      await _localDataSource.saveFavoriteTvShow(model);
      return;
    }
    await remoteSync.syncWithRollback(
      mediaType: MediaType.tv,
      mediaId: details.id,
      favorite: true,
      applyLocal: () => _localDataSource.saveFavoriteTvShow(model),
      rollbackLocal: () => _localDataSource.removeFavoriteTvShow(details.id),
    );
  }

  @override
  Future<void> removeFavoriteTvShow(int tvId) async {
    final previous = _localDataSource.getFavoriteTvShow(tvId);
    final remoteSync = _favoritesRemoteSync;
    if (remoteSync == null) {
      await _localDataSource.removeFavoriteTvShow(tvId);
      return;
    }
    await remoteSync.syncWithRollback(
      mediaType: MediaType.tv,
      mediaId: tvId,
      favorite: false,
      applyLocal: () => _localDataSource.removeFavoriteTvShow(tvId),
      rollbackLocal: () async {
        if (previous != null) {
          await _localDataSource.saveFavoriteTvShow(previous);
        }
      },
    );
  }
}
