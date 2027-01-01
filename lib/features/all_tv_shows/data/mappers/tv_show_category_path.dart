import 'package:popular_movies/core/network/api_constants.dart';

import '../../domain/entities/tv_show_category.dart';

extension TvShowCategoryPath on TvShowCategory {
  String get path => switch (this) {
    TvShowCategory.airingToday => ApiConstants.airingTodayTvShows,
    TvShowCategory.onTheAir => ApiConstants.onTheAirTvShows,
    TvShowCategory.popular => ApiConstants.popularTvShows,
    TvShowCategory.topRated => ApiConstants.topRatedTvShows,
  };
}
