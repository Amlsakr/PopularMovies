import 'package:injectable/injectable.dart';
import 'package:popular_movies/features/favorites/data/datasource/favorites_local_data_source.dart';
import 'package:popular_movies/features/favorites/data/models/favorite_media_model.dart';

import '../../domain/entities/search_media_type.dart';

class CachedSearchItemMetadata {
  const CachedSearchItemMetadata({this.runtimeMinutes, this.seasonsCount});

  final int? runtimeMinutes;
  final int? seasonsCount;
}

abstract interface class SearchLocalDataSource {
  String get language;

  Set<int> getFavoriteIds(SearchMediaType mediaType);

  Stream<void> watchFavoritesChanges();

  Future<void> saveFavoriteIds(SearchMediaType mediaType, Set<int> ids);

  Future<void> saveFavoriteItem(FavoriteMediaModel item);

  FavoriteMediaModel? getFavoriteItem(SearchMediaType mediaType, int id);

  Future<void> removeFavoriteItem(MediaType mediaType, int id);

  CachedSearchItemMetadata? getCachedItemMetadata({
    required int id,
    required SearchMediaType mediaType,
  });
}

@LazySingleton(as: SearchLocalDataSource)
class SearchLocalDataSourceImpl implements SearchLocalDataSource {
  const SearchLocalDataSourceImpl(this._favoritesLocalDataSource);

  final FavoritesLocalDataSource _favoritesLocalDataSource;

  @override
  String get language => _favoritesLocalDataSource.language;

  @override
  Set<int> getFavoriteIds(SearchMediaType mediaType) =>
      _favoritesLocalDataSource.getFavoriteIds(mediaType);

  @override
  Stream<void> watchFavoritesChanges() =>
      _favoritesLocalDataSource.watchChanges();

  @override
  Future<void> saveFavoriteIds(SearchMediaType mediaType, Set<int> ids) =>
      _favoritesLocalDataSource.syncFavoriteIds(mediaType, ids);

  @override
  Future<void> saveFavoriteItem(FavoriteMediaModel item) =>
      _favoritesLocalDataSource.saveFavorite(item);

  @override
  FavoriteMediaModel? getFavoriteItem(SearchMediaType mediaType, int id) =>
      _favoritesLocalDataSource.getFavorite(mediaType, id);

  @override
  Future<void> removeFavoriteItem(MediaType mediaType, int id) =>
      _favoritesLocalDataSource.removeFavorite(mediaType, id);

  @override
  CachedSearchItemMetadata? getCachedItemMetadata({
    required int id,
    required SearchMediaType mediaType,
  }) {
    final cached = _favoritesLocalDataSource.getCachedDetailsMetadata(
      mediaType: mediaType,
      id: id,
    );
    if (cached == null) return null;
    return CachedSearchItemMetadata(
      runtimeMinutes: cached.runtimeMinutes,
      seasonsCount: cached.seasonsCount,
    );
  }
}
