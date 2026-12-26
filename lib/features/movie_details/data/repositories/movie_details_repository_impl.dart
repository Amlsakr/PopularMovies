import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/repositories/cached_media_details_loader.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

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
    NetworkInfo networkInfo,
  ) : this.withClock(
        remoteDataSource,
        localDataSource,
        networkInfo,
        DateTime.now,
      );

  @visibleForTesting
  MovieDetailsRepositoryImpl.withClock(
    this._remoteDataSource,
    this._localDataSource,
    NetworkInfo networkInfo,
    DateTime Function() clock,
  ) : _loader = CachedMediaDetailsLoader<MovieDetailsModel, MovieDetails>(
        networkInfo: networkInfo,
        clock: clock,
        maxMemoryEntries: AppConstants.movieDetailsMemoryCacheMaxEntries,
        ttl: AppConstants.movieDetailsCacheTtl,
      );

  final MovieDetailsRemoteDataSource _remoteDataSource;
  final MovieDetailsLocalDataSource _localDataSource;
  final CachedMediaDetailsLoader<MovieDetailsModel, MovieDetails> _loader;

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
  Future<void> saveFavoriteMovieIds(Set<int> movieIds) =>
      _localDataSource.saveFavoriteMovieIds(movieIds);
}
