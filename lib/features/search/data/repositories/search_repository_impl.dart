import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/mappers/paginated_response_mapper.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import 'package:popular_movies/core/domain/repositories/genre_repository.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/repository_guard.dart';
import 'package:popular_movies/core/utils/pagination_helpers.dart';
import 'package:popular_movies/features/favorites/data/mappers/favorite_media_mappers.dart';
import 'package:popular_movies/features/favorites/data/services/favorites_remote_sync.dart';

import '../../domain/entities/search_media_type.dart';
import '../../domain/entities/search_result_item.dart';
import '../../domain/repositories/search_repository.dart';
import '../datasource/search_local_data_source.dart';
import '../datasource/search_remote_data_source.dart';
import '../mappers/search_mappers.dart';

@LazySingleton(as: SearchRepository)
class SearchRepositoryImpl implements SearchRepository {
  const SearchRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._genreRepository,
    this._networkInfo, [
    this._favoritesRemoteSync,
  ]);

  final SearchRemoteDataSource _remoteDataSource;
  final SearchLocalDataSource _localDataSource;
  final GenreRepository _genreRepository;
  final NetworkInfo _networkInfo;
  final FavoritesRemoteSync? _favoritesRemoteSync;

  @override
  Future<Result<List<Genre>>> getGenres(
    SearchMediaType mediaType, {
    bool forceRefresh = false,
  }) => _genreRepository.getGenres(mediaType, forceRefresh: forceRefresh);

  @override
  Future<Result<PaginatedResult<SearchResultItem>>> searchMedia({
    required String query,
    required SearchMediaType mediaType,
    int? year,
    int page = 1,
  }) {
    final safePage = normalizePage(page);

    return guardRemoteCall(
      networkInfo: _networkInfo,
      action: () async {
        final genreMapFuture = _genreRepository.resolveGenreMapBestEffort(
          mediaType,
        );

        switch (mediaType) {
          case SearchMediaType.movie:
            final responseFuture = _remoteDataSource.searchMovies(
              query: query,
              year: year,
              page: safePage,
            );
            final response = await responseFuture;
            final genreMap = await genreMapFuture;
            final entity = response.toEntity((model) {
              final cached = _localDataSource.getCachedItemMetadata(
                id: model.id ?? 0,
                mediaType: SearchMediaType.movie,
              );
              return model.toSearchEntity(
                genreMap: genreMap,
                cachedRuntimeMinutes: cached?.runtimeMinutes,
              );
            });
            return PaginatedResult<SearchResultItem>(
              items: entity.items
                  .where((item) => item.id > 0)
                  .toList(growable: false),
              page: entity.page,
              totalPages: entity.totalPages,
              totalResults: entity.totalResults,
            );

          case SearchMediaType.tv:
            final responseFuture = _remoteDataSource.searchTvShows(
              query: query,
              year: year,
              page: safePage,
            );
            final response = await responseFuture;
            final genreMap = await genreMapFuture;
            final entity = response.toEntity((model) {
              final cached = _localDataSource.getCachedItemMetadata(
                id: model.id ?? 0,
                mediaType: SearchMediaType.tv,
              );
              return model.toSearchEntity(
                genreMap: genreMap,
                cachedRuntimeMinutes: cached?.runtimeMinutes,
                cachedSeasonsCount: cached?.seasonsCount,
              );
            });
            return PaginatedResult<SearchResultItem>(
              items: entity.items
                  .where((item) => item.id > 0)
                  .toList(growable: false),
              page: entity.page,
              totalPages: entity.totalPages,
              totalResults: entity.totalResults,
            );
        }
      },
    );
  }

  @override
  Set<int> getFavoriteIds(SearchMediaType mediaType) =>
      _localDataSource.getFavoriteIds(mediaType);

  @override
  Stream<void> watchFavoritesChanges() =>
      _localDataSource.watchFavoritesChanges();

  @override
  Future<void> saveFavoriteIds(SearchMediaType mediaType, Set<int> ids) =>
      _localDataSource.saveFavoriteIds(mediaType, ids);

  @override
  Future<void> saveFavoriteItem(SearchResultItem item) async {
    final model = item
        .toFavoriteMedia(languageCode: _localDataSource.language)
        .toModel();
    final remoteSync = _favoritesRemoteSync;
    if (remoteSync == null) {
      await _localDataSource.saveFavoriteItem(model);
      return;
    }
    await remoteSync.syncWithRollback(
      mediaType: item.mediaType,
      mediaId: item.id,
      favorite: true,
      applyLocal: () => _localDataSource.saveFavoriteItem(model),
      rollbackLocal: () =>
          _localDataSource.removeFavoriteItem(item.mediaType, item.id),
    );
  }

  @override
  Future<void> removeFavoriteItem(SearchMediaType mediaType, int id) async {
    final previous = _localDataSource.getFavoriteItem(mediaType, id);
    final remoteSync = _favoritesRemoteSync;
    if (remoteSync == null) {
      await _localDataSource.removeFavoriteItem(mediaType, id);
      return;
    }
    await remoteSync.syncWithRollback(
      mediaType: mediaType,
      mediaId: id,
      favorite: false,
      applyLocal: () => _localDataSource.removeFavoriteItem(mediaType, id),
      rollbackLocal: () async {
        if (previous != null) {
          await _localDataSource.saveFavoriteItem(previous);
        }
      },
    );
  }

  @override
  List<SearchResultItem> hydrateCachedMetadata(List<SearchResultItem> items) {
    var changed = false;
    final hydrated = <SearchResultItem>[];
    for (final item in items) {
      if (item.runtimeMinutes != null || item.seasonsCount != null) {
        hydrated.add(item);
        continue;
      }
      final cached = _localDataSource.getCachedItemMetadata(
        id: item.id,
        mediaType: item.mediaType,
      );
      if (cached != null &&
          (cached.runtimeMinutes != null || cached.seasonsCount != null)) {
        changed = true;
        hydrated.add(
          item.copyWith(
            runtimeMinutes: cached.runtimeMinutes,
            seasonsCount: cached.seasonsCount,
          ),
        );
      } else {
        hydrated.add(item);
      }
    }
    return changed ? List<SearchResultItem>.unmodifiable(hydrated) : items;
  }
}
