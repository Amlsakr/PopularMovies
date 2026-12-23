import 'package:popular_movies/core/error/result.dart';

import '../entities/tv_show_details.dart';

abstract interface class TvShowDetailsRepository {
  Future<Result<TvShowDetails>> getTvShowDetails(
    int tvId, {
    bool forceRefresh = false,
  });

  Set<int> getFavoriteTvShowIds();

  Future<void> saveFavoriteTvShowIds(Set<int> tvShowIds);

  Set<int> getWatchlistTvShowIds();

  Future<void> saveWatchlistTvShowIds(Set<int> tvShowIds);
}
