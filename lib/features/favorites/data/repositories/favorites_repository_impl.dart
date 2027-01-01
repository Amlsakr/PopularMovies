import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/mappers/media_model_mapper_helpers.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/repositories/genre_repository.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/tmdb_image_url.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/features/movie_details/domain/repositories/movie_details_repository.dart';
import 'package:popular_movies/features/tv_show_details/domain/repositories/tv_show_details_repository.dart';

import '../../domain/entities/favorite_media.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasource/favorites_local_data_source.dart';
import '../datasource/favorites_remote_data_source.dart';
import '../mappers/favorite_media_mappers.dart';
import '../models/favorite_media_model.dart';
import '../services/favorites_remote_sync.dart';

@LazySingleton(as: FavoritesRepository)
class FavoritesRepositoryImpl implements FavoritesRepository {
  const FavoritesRepositoryImpl(
    this._localDataSource,
    this._movieDetailsRepository,
    this._tvShowDetailsRepository,
    this._genreRepository,
    this._networkInfo, [
    this._remoteDataSource,
    this._remoteSync,
  ]);

  final FavoritesLocalDataSource _localDataSource;
  final MovieDetailsRepository _movieDetailsRepository;
  final TvShowDetailsRepository _tvShowDetailsRepository;
  final GenreRepository _genreRepository;
  final NetworkInfo _networkInfo;
  final FavoritesRemoteDataSource? _remoteDataSource;
  final FavoritesRemoteSync? _remoteSync;

  @override
  Stream<void> watchFavorites() => _localDataSource.watchChanges();

  @override
  List<FavoriteMedia> getFavorites({MediaType? mediaType}) => _localDataSource
      .getFavorites(mediaType: mediaType)
      .map((model) => model.toEntity())
      .toList(growable: false);

  @override
  Set<int> getFavoriteIds(MediaType mediaType) =>
      _localDataSource.getFavoriteIds(mediaType);

  @override
  Future<void> saveFavorite(FavoriteMedia item) async {
    final previous = _localDataSource.getFavorite(item.mediaType, item.id);
    final remoteSync = _remoteSync;
    if (remoteSync == null) {
      await _localDataSource.saveFavorite(item.toModel());
      return;
    }
    await remoteSync.syncWithRollback(
      mediaType: item.mediaType,
      mediaId: item.id,
      favorite: true,
      applyLocal: () => _localDataSource.saveFavorite(item.toModel()),
      rollbackLocal: () => previous != null
          ? _localDataSource.saveFavorite(previous)
          : _localDataSource.removeFavorite(item.mediaType, item.id),
    );
  }

  @override
  Future<void> removeFavorite({
    required MediaType mediaType,
    required int id,
  }) async {
    final previous = _localDataSource.getFavorite(mediaType, id);
    final remoteSync = _remoteSync;
    if (remoteSync == null) {
      await _localDataSource.removeFavorite(mediaType, id);
      return;
    }
    await remoteSync.syncWithRollback(
      mediaType: mediaType,
      mediaId: id,
      favorite: false,
      applyLocal: () => _localDataSource.removeFavorite(mediaType, id),
      rollbackLocal: () async {
        if (previous != null) {
          await _localDataSource.saveFavorite(previous);
        }
      },
    );
  }

  @override
  Future<List<FavoriteMedia>> hydrateFavorites(
    MediaType mediaType, {
    bool forceRefresh = false,
  }) async {
    await _localDataSource.migrateLegacyFavoritesIfNeeded();
    final currentLang = _localDataSource.language;

    final isConnected = await _networkInfo.isConnected;
    if (isConnected) {
      await _pullRemoteFavoritesIfSignedIn(
        mediaType,
        currentLang: currentLang,
      );
    }

    final items = getFavorites(mediaType: mediaType);
    if (items.isEmpty) return items;

    final candidates = items
        .where(
          (item) =>
              forceRefresh ||
              item.needsMetadataEnrichment ||
              item.needsRefreshForLanguage(currentLang),
        )
        .toList(growable: false);
    if (candidates.isEmpty) return items;

    if (mediaType == MediaType.tv) {
      await _enrichTvGenresLocally(candidates);
    }

    if (!isConnected) {
      return getFavorites(mediaType: mediaType);
    }

    final batchSize = AppConstants.favoritesHydrationConcurrency;
    for (var i = 0; i < candidates.length; i += batchSize) {
      final end = (i + batchSize) > candidates.length
          ? candidates.length
          : (i + batchSize);
      final batch = candidates.sublist(i, end);
      await Future.wait(
        batch.map(
          (item) => _hydrateSingleItem(
            item,
            currentLang: currentLang,
            forceRefresh: forceRefresh,
          ),
        ),
      );
    }

    return getFavorites(mediaType: mediaType);
  }

  @override
  Future<void> clearAll() => _localDataSource.clearAll();

  @override
  List<FavoriteMedia> getPendingGuestFavoritesToMerge() {
    final owner = _localDataSource.activeOwner;
    if (owner == AppConstants.favoritesOwnerGuest) return const [];

    final guestItems = _localDataSource.getFavoritesForOwner(
      AppConstants.favoritesOwnerGuest,
    );
    if (guestItems.isEmpty) return const [];

    final accountKeys = <String>{
      for (final model in _localDataSource.getFavoritesForOwner(owner))
        '${model.mediaType}_${model.id}',
    };

    return guestItems
        .where((model) => !accountKeys.contains('${model.mediaType}_${model.id}'))
        .map((model) => model.toEntity())
        .toList(growable: false);
  }

  @override
  Future<void> mergeGuestFavorites() async {
    final owner = _localDataSource.activeOwner;
    if (owner == AppConstants.favoritesOwnerGuest) return;

    final pending = getPendingGuestFavoritesToMerge();
    if (pending.isEmpty) {
      await _localDataSource.clearOwner(AppConstants.favoritesOwnerGuest);
      return;
    }

    if (!await _networkInfo.isConnected) {
      throw const NetworkFailure();
    }

    var allSucceeded = true;
    Object? lastError;
    for (final item in pending) {
      try {
        await saveFavorite(item);
      } catch (error) {
        allSucceeded = false;
        lastError = error;
      }
    }
    if (allSucceeded) {
      await _localDataSource.clearOwner(AppConstants.favoritesOwnerGuest);
    } else if (lastError != null) {
      throw lastError;
    }
  }

  @override
  Future<void> discardGuestFavorites() =>
      _localDataSource.clearOwner(AppConstants.favoritesOwnerGuest);

  Future<void> _pullRemoteFavoritesIfSignedIn(
    MediaType mediaType, {
    required String currentLang,
  }) async {
    final remoteDataSource = _remoteDataSource;
    final remoteSync = _remoteSync;
    if (remoteDataSource == null || remoteSync == null) return;

    try {
      final session = await remoteSync.getActiveSession();
      if (session == null) return;

      final existingById = <int, FavoriteMediaModel>{
        for (final model in _localDataSource.getFavorites(mediaType: mediaType))
          model.id: model,
      };
      final genreMap = await _genreRepository.resolveGenreMapBestEffort(
        mediaType,
      );
      final remoteIds = <int>{};
      final modelsToSave = <FavoriteMediaModel>[];
      final nowMillis = DateTime.now().millisecondsSinceEpoch;
      var page = 1;
      var totalPages = 1;
      var orderOffset = 0;

      final owner = _localDataSource.activeOwner;
      do {
        if (mediaType == MediaType.movie) {
          final response = await remoteDataSource.getFavoriteMovies(
            accountId: session.accountId,
            sessionId: session.sessionId,
            page: page,
          );
          totalPages = response.totalPages;
          for (final movie in response.results) {
            final id = movie.id ?? 0;
            if (id <= 0) continue;
            remoteIds.add(id);
            modelsToSave.add(
              _buildFavoriteModelFromRemote(
                id: id,
                mediaType: MediaType.movie,
                title: resolvePreferredTitle(movie.title, movie.originalTitle),
                overview: movie.overview ?? '',
                posterPath: movie.posterPath,
                backdropPath: movie.backdropPath,
                releaseDate: movie.releaseDate,
                voteAverage: movie.voteAverage ?? 0.0,
                voteCount: movie.voteCount ?? 0,
                genreIds: movie.genreIds,
                originalLanguage: movie.originalLanguage,
                genreMap: genreMap,
                existing: existingById[id],
                fallbackSavedAtMillis: nowMillis - orderOffset,
                languageCode: currentLang,
                owner: owner,
              ),
            );
            orderOffset++;
          }
        } else {
          final response = await remoteDataSource.getFavoriteTvShows(
            accountId: session.accountId,
            sessionId: session.sessionId,
            page: page,
          );
          totalPages = response.totalPages;
          for (final show in response.results) {
            final id = show.id ?? 0;
            if (id <= 0) continue;
            remoteIds.add(id);
            modelsToSave.add(
              _buildFavoriteModelFromRemote(
                id: id,
                mediaType: MediaType.tv,
                title: resolvePreferredTitle(show.name, show.originalName),
                overview: show.overview ?? '',
                posterPath: show.posterPath,
                backdropPath: show.backdropPath,
                releaseDate: show.firstAirDate,
                voteAverage: show.voteAverage ?? 0.0,
                voteCount: show.voteCount ?? 0,
                genreIds: show.genreIds,
                originalLanguage: show.originalLanguage,
                genreMap: genreMap,
                existing: existingById[id],
                fallbackSavedAtMillis: nowMillis - orderOffset,
                languageCode: currentLang,
                owner: owner,
              ),
            );
            orderOffset++;
          }
        }
        page++;
      } while (page <= totalPages && page <= AppConstants.favoritesSyncMaxPages);

      await _localDataSource.saveFavorites(modelsToSave);

      // Only prune local items that no longer exist on TMDB when we fetched
      // the full list (not truncated by favoritesSyncMaxPages).
      if (totalPages <= AppConstants.favoritesSyncMaxPages) {
        for (final existingId in existingById.keys) {
          if (!remoteIds.contains(existingId)) {
            await _localDataSource.removeFavorite(mediaType, existingId);
          }
        }
      }
    } catch (_) {
      // Keep local Hive snapshots on transient remote sync failures.
    }
  }

  FavoriteMediaModel _buildFavoriteModelFromRemote({
    required int id,
    required MediaType mediaType,
    required String title,
    required String overview,
    required String? posterPath,
    required String? backdropPath,
    required String? releaseDate,
    required double voteAverage,
    required int voteCount,
    required List<int> genreIds,
    required String? originalLanguage,
    required Map<int, Genre> genreMap,
    required FavoriteMediaModel? existing,
    required int fallbackSavedAtMillis,
    required String languageCode,
    required String owner,
  }) {
    final resolvedIds = <int>[];
    final resolvedNames = <String>[];
    for (final gid in genreIds) {
      final genre = genreMap[gid];
      if (genre != null) {
        resolvedIds.add(genre.id);
        resolvedNames.add(genre.name);
      }
    }
    return FavoriteMediaModel(
      id: id,
      mediaType: mediaType.name,
      title: title,
      overview: overview,
      posterUrl: resolveTmdbImageUrl(posterPath),
      backdropUrl: resolveTmdbImageUrl(backdropPath),
      releaseDate: releaseDate,
      voteAverage: voteAverage,
      voteCount: voteCount,
      genreIds: List<int>.unmodifiable(genreIds),
      resolvedGenreIds: List<int>.unmodifiable(resolvedIds),
      resolvedGenreNames: List<String>.unmodifiable(resolvedNames),
      originalLanguage: originalLanguage,
      runtimeMinutes: existing?.runtimeMinutes,
      seasonsCount: existing?.seasonsCount,
      savedAtMillis: existing?.savedAtMillis ?? fallbackSavedAtMillis,
      languageCode: languageCode,
      owner: owner,
    );
  }

  Future<void> _enrichTvGenresLocally(List<FavoriteMedia> candidates) async {
    final needsGenres = candidates
        .where((item) => item.genres.isEmpty && item.genreIds.isNotEmpty)
        .toList(growable: false);
    if (needsGenres.isEmpty) return;

    final genreMap = await _genreRepository.resolveGenreMapBestEffort(
      MediaType.tv,
    );
    if (genreMap.isEmpty) return;

    for (final item in needsGenres) {
      final resolved = <Genre>[
        for (final id in item.genreIds)
          if (genreMap.containsKey(id)) genreMap[id]!,
      ];
      if (resolved.isNotEmpty) {
        await _localDataSource.saveFavorite(
          item.copyWith(genres: List<Genre>.unmodifiable(resolved)).toModel(),
        );
      }
    }
  }

  Future<void> _hydrateSingleItem(
    FavoriteMedia item, {
    required String currentLang,
    required bool forceRefresh,
  }) async {
    try {
      switch (item.mediaType) {
        case MediaType.movie:
          final result = await _movieDetailsRepository.getMovieDetails(
            item.id,
            forceRefresh: forceRefresh,
          );
          final details = result.valueOrNull;
          if (details != null) {
            await _localDataSource.saveFavorite(
              details
                  .toFavoriteMedia(
                    languageCode: currentLang,
                    savedAt: item.savedAt,
                  )
                  .toModel(),
            );
          }
        case MediaType.tv:
          final result = await _tvShowDetailsRepository.getTvShowDetails(
            item.id,
            forceRefresh: forceRefresh,
          );
          final details = result.valueOrNull;
          if (details != null) {
            await _localDataSource.saveFavorite(
              details
                  .toFavoriteMedia(
                    languageCode: currentLang,
                    savedAt: item.savedAt,
                  )
                  .toModel(),
            );
          }
      }
    } catch (_) {
      // Keep the existing snapshot if enriching a single item fails.
    }
  }
}
