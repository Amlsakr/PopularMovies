import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';
import 'package:popular_movies/core/error/result.dart';

import '../entities/tv_show_category.dart';

abstract interface class TvShowsRepository {
  /// Fetches a paginated list of TV shows for the given [category]
  /// (airingToday, onTheAir, popular, topRated).
  Future<Result<PaginatedResult<TvShow>>> getTvShows({
    required TvShowCategory category,
    int page = 1,
  });

  /// Returns locally persisted favorite TV show IDs.
  Set<int> getFavoriteTvShowIds();

  /// Persists the given set of favorite TV show IDs locally.
  Future<void> saveFavoriteTvShowIds(Set<int> tvShowIds);
}
