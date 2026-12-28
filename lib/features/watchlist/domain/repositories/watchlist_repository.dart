import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import 'package:popular_movies/core/error/result.dart';

import '../entities/watchlist_media.dart';

abstract interface class WatchlistRepository {
  Future<Result<PaginatedResult<WatchlistMedia>>> getWatchlist({
    required MediaType mediaType,
    int page = 1,
  });

  Future<Result<void>> setWatchlist({
    required MediaType mediaType,
    required int mediaId,
    required bool watchlist,
  });
}
