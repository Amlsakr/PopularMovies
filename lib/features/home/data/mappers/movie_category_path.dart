import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/features/home/domain/entities/movie_category.dart';

extension MovieCategoryPath on MovieCategory {
  String get path => switch (this) {
    MovieCategory.popular => ApiConstants.popularMovies,
    MovieCategory.topRated => ApiConstants.topRatedMovies,
    MovieCategory.upcoming => ApiConstants.upcomingMovies,
    MovieCategory.nowPlaying => ApiConstants.nowPlayingMovies,
  };
}
