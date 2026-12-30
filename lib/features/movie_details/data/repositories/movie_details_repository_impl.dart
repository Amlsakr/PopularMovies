import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/repositories/cached_media_details_loader.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/features/favorites/data/mappers/favorite_media_mappers.dart';
import 'package:popular_movies/features/favorites/data/services/favorites_remote_sync.dart';

import '../../domain/entities/movie_details.dart';
import '../../domain/repositories/movie_details_repository.dart';
import '../datasource/movie_details_local_data_source.dart';
import '../datasource/movie_details_remote_data_source.dart';
import '../mappers/movie_details_mappers.dart';
import '../models/movie_details_model.dart';

@LazySingleton(as: MovieDetailsRepository)
class MovieDetailsRepositoryImpl implements MovieDetailsRepository {
  MovieDetailsRepositoryImpl(
    MovieDetailsRemoteDataSource remoteDataSource,
    MovieDetailsLocalDataSource localDataSource,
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
  MovieDetailsRepositoryImpl.withClock(
    this._remoteDataSource,
    this._localDataSource,
    NetworkInfo networkInfo,
    DateTime Function() clock, [
    this._favoritesRemoteSync,
  ]) : _loader = CachedMediaDetailsLoader<MovieDetailsModel, MovieDetails>(
        networkInfo: networkInfo,
        clock: clock,
        maxMemoryEntries: AppConstants.movieDetailsMemoryCacheMaxEntries,
        ttl: AppConstants.movieDetailsCacheTtl,
      );

  final MovieDetailsRemoteDataSource _remoteDataSource;
  final MovieDetailsLocalDataSource _localDataSource;
  final CachedMediaDetailsLoader<MovieDetailsModel, MovieDetails> _loader;
  final FavoritesRemoteSync? _favoritesRemoteSync;

  @visibleForTesting
  int get memoryCacheSize => _loader.memoryCacheSize;

  @override
  Future<Result<MovieDetails>> getMovieDetails(
    int movieId, {
    bool forceRefresh = false,
  }) => _loader.load(
    id: movieId,
    forceRefresh: forceRefresh,
    getLanguage: () => _localDataSource.language,
    readLocal: _localDataSource.getCachedMovieDetails,
    readLocalTimestamp: _localDataSource.getCachedMovieDetailsTimestamp,
    writeLocal: _localDataSource.cacheMovieDetails,
    fetchRemote: _remoteDataSource.getMovieDetails,
    toEntity: (model) => model.toEntity(),
  );

  @override
  Set<int> getFavoriteMovieIds() => _localDataSource.getFavoriteMovieIds();

  @override
  Future<void> saveFavoriteMovieIds(Set<int> movieIds) async {
    final previousIds = _localDataSource.getFavoriteMovieIds();
    await _localDataSource.saveFavoriteMovieIds(movieIds);
    final remoteSync = _favoritesRemoteSync;
    if (remoteSync == null) return;
    try {
      for (final id in movieIds.difference(previousIds)) {
        await remoteSync.syncFavorite(
          mediaType: MediaType.movie,
          mediaId: id,
          favorite: true,
        );
      }
      for (final id in previousIds.difference(movieIds)) {
        await remoteSync.syncFavorite(
          mediaType: MediaType.movie,
          mediaId: id,
          favorite: false,
        );
      }
    } catch (_) {
      await _localDataSource.saveFavoriteMovieIds(previousIds);
      rethrow;
    }
  }

  @override
  Future<void> saveFavoriteMovie(MovieDetails details) async {
    final model = details
        .toFavoriteMedia(languageCode: _localDataSource.language)
        .toModel();
    final remoteSync = _favoritesRemoteSync;
    if (remoteSync == null) {
      await _localDataSource.saveFavoriteMovie(model);
      return;
    }
    await remoteSync.syncWithRollback(
      mediaType: MediaType.movie,
      mediaId: details.id,
      favorite: true,
      applyLocal: () => _localDataSource.saveFavoriteMovie(model),
      rollbackLocal: () => _localDataSource.removeFavoriteMovie(details.id),
    );
  }

  @override
  Future<void> removeFavoriteMovie(int movieId) async {
    final previous = _localDataSource.getFavoriteMovie(movieId);
    final remoteSync = _favoritesRemoteSync;
    if (remoteSync == null) {
      await _localDataSource.removeFavoriteMovie(movieId);
      return;
    }
    await remoteSync.syncWithRollback(
      mediaType: MediaType.movie,
      mediaId: movieId,
      favorite: false,
      applyLocal: () => _localDataSource.removeFavoriteMovie(movieId),
      rollbackLocal: () async {
        if (previous != null) {
          await _localDataSource.saveFavoriteMovie(previous);
        }
      },
    );
  }
}
