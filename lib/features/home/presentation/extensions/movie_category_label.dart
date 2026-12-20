import '../../domain/entities/movie_category.dart';

extension MovieCategoryLabel on MovieCategory {
  String get label => switch (this) {
    MovieCategory.popular => 'Popular',
    MovieCategory.topRated => 'Top Rated',
    MovieCategory.upcoming => 'Upcoming',
    MovieCategory.nowPlaying => 'Now Playing',
  };
}
