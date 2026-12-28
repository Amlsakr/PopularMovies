import 'package:popular_movies/core/domain/entities/media_type.dart';

import '../entities/favorite_media.dart';

abstract interface class FavoritesRepository {
  Stream<void> watchFavorites();

  List<FavoriteMedia> getFavorites({MediaType? mediaType});

  Set<int> getFavoriteIds(MediaType mediaType);

  Future<void> saveFavorite(FavoriteMedia item);

  Future<void> removeFavorite({required MediaType mediaType, required int id});

  Future<List<FavoriteMedia>> hydrateFavorites(
    MediaType mediaType, {
    bool forceRefresh = false,
  });

  Future<void> clearAll();

  List<FavoriteMedia> getPendingGuestFavoritesToMerge();

  Future<void> mergeGuestFavorites();

  Future<void> discardGuestFavorites();
}
