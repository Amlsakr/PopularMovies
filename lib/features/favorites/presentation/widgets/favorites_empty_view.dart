import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/media_collection_empty_view.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class FavoritesEmptyView extends StatelessWidget {
  const FavoritesEmptyView({
    super.key,
    required this.mediaType,
    this.onExploreTap,
  });

  final MediaType mediaType;
  final VoidCallback? onExploreTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = AppLocalizations.of(context)!;

    return MediaCollectionEmptyView(
      mediaType: mediaType,
      movieIcon: Icons.favorite_border_rounded,
      tvIcon: Icons.favorite_border_rounded,
      movieTitle: locale.noFavoriteMoviesTitle,
      tvTitle: locale.noFavoriteTvShowsTitle,
      movieMessage: locale.noFavoriteMoviesSubtitle,
      tvMessage: locale.noFavoriteTvShowsSubtitle,
      movieActionLabel: locale.exploreMovies,
      tvActionLabel: locale.exploreTvShows,
      iconColor: colors.crimsonApprox,
      onExploreMovies: onExploreTap,
      onExploreTvShows: onExploreTap,
    );
  }
}
