import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import 'package:popular_movies/core/error/result.dart';

import '../entities/search_media_type.dart';
import '../entities/search_result_item.dart';

abstract interface class SearchRepository {
  Future<Result<List<Genre>>> getGenres(
    SearchMediaType mediaType, {
    bool forceRefresh = false,
  });

  Future<Result<PaginatedResult<SearchResultItem>>> searchMedia({
    required String query,
    required SearchMediaType mediaType,
    int? year,
    int page = 1,
  });

  Set<int> getFavoriteIds(SearchMediaType mediaType);

  Stream<void> watchFavoritesChanges();

  Future<void> saveFavoriteIds(SearchMediaType mediaType, Set<int> ids);

  Future<void> saveFavoriteItem(SearchResultItem item);

  Future<void> removeFavoriteItem(SearchMediaType mediaType, int id);

  List<SearchResultItem> hydrateCachedMetadata(List<SearchResultItem> items);
}
