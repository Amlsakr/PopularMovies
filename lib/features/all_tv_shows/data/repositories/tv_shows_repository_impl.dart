import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/mappers/paginated_response_mapper.dart';
import 'package:popular_movies/core/data/mappers/tv_show_mapper.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';
import 'package:popular_movies/core/domain/repositories/genre_repository.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/repository_guard.dart';
import 'package:popular_movies/core/utils/pagination_helpers.dart';
import 'package:popular_movies/features/favorites/data/mappers/favorite_media_mappers.dart';
import 'package:popular_movies/features/favorites/data/services/favorites_remote_sync.dart';

import '../../domain/entities/tv_show_category.dart';
import '../../domain/repositories/tv_shows_repository.dart';
import '../datasource/tv_shows_local_data_source.dart';
import '../datasource/tv_shows_remote_data_source.dart';

@LazySingleton(as: TvShowsRepository)
class TvShowsRepositoryImpl implements TvShowsRepository {
  TvShowsRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._networkInfo,
    this._genreRepository, [
    this._favoritesRemoteSync,
  ]);

  final TvShowsRemoteDataSource _remoteDataSource;
  final TvShowsLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;
  final GenreRepository _genreRepository;
  final FavoritesRemoteSync? _favoritesRemoteSync;

  @override
  Future<Result<PaginatedResult<TvShow>>> getTvShows({
    required TvShowCategory category,
    int page = 1,
  }) {
    final safePage = normalizePage(page);
    return guardRemoteCall(
      networkInfo: _networkInfo,
      action: () async {
        final response = await _remoteDataSource.getTvShows(
          category: category,
          page: safePage,
        );
        return response.toEntity((model) => model.toEntity());
      },
    );
  }

  @override
  Set<int> getFavoriteTvShowIds() => _localDataSource.getFavoriteTvShowIds();

  @override
  Stream<void> watchFavoritesChanges() =>
      _localDataSource.watchFavoritesChanges();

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
  Future<void> saveFavoriteTvShow(TvShow show) async {
    final cached = _localDataSource.getCachedTvShowMetadata(show.id);
    final genreMap = show.genreIds.isNotEmpty
        ? await _genreRepository.resolveGenreMapBestEffort(MediaType.tv)
        : const <int, Genre>{};
    final genres = <Genre>[
      for (final id in show.genreIds)
        if (genreMap.containsKey(id)) genreMap[id]!,
    ];
    final model = show
        .toFavoriteMedia(
          languageCode: _localDataSource.language,
          genres: genres,
          cachedRuntimeMinutes: cached?.runtimeMinutes,
          cachedSeasonsCount: cached?.seasonsCount,
        )
        .toModel();
    final remoteSync = _favoritesRemoteSync;
    if (remoteSync == null) {
      await _localDataSource.saveFavoriteTvShow(model);
      return;
    }
    await remoteSync.syncWithRollback(
      mediaType: MediaType.tv,
      mediaId: show.id,
      favorite: true,
      applyLocal: () => _localDataSource.saveFavoriteTvShow(model),
      rollbackLocal: () => _localDataSource.removeFavoriteTvShow(show.id),
    );
  }

  @override
  Future<void> removeFavoriteTvShow(int tvShowId) async {
    final previous = _localDataSource.getFavoriteTvShow(tvShowId);
    final remoteSync = _favoritesRemoteSync;
    if (remoteSync == null) {
      await _localDataSource.removeFavoriteTvShow(tvShowId);
      return;
    }
    await remoteSync.syncWithRollback(
      mediaType: MediaType.tv,
      mediaId: tvShowId,
      favorite: false,
      applyLocal: () => _localDataSource.removeFavoriteTvShow(tvShowId),
      rollbackLocal: () async {
        if (previous != null) {
          await _localDataSource.saveFavoriteTvShow(previous);
        }
      },
    );
  }
}
