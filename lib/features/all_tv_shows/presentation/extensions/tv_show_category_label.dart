import 'package:popular_movies/l10n/app_localizations.dart';

import '../../domain/entities/tv_show_category.dart';

extension TvShowCategoryLabel on TvShowCategory {
  String localizedLabel(AppLocalizations locale) => switch (this) {
    TvShowCategory.airingToday => locale.airingToday,
    TvShowCategory.onTheAir => locale.onTheAir,
    TvShowCategory.popular => locale.popular,
    TvShowCategory.topRated => locale.topRated,
  };
}
