import 'package:popular_movies/l10n/app_localizations.dart';

import '../../domain/entities/movie_category.dart';

extension MovieCategoryLabel on MovieCategory {
  String localizedLabel(AppLocalizations locale) => switch (this) {
    MovieCategory.popular => locale.popular,
    MovieCategory.topRated => locale.topRated,
    MovieCategory.upcoming => locale.upcoming,
    MovieCategory.nowPlaying => locale.nowPlaying,
  };
}
