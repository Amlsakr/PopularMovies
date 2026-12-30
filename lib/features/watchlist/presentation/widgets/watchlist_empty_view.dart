import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/media_collection_empty_view.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class WatchlistEmptyView extends StatelessWidget {
  const WatchlistEmptyView({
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
      movieIcon: Icons.bookmark_border_rounded,
      tvIcon: Icons.bookmark_border_rounded,
      movieTitle: locale.noWatchlistMoviesTitle,
      tvTitle: locale.noWatchlistTvShowsTitle,
      movieMessage: locale.noWatchlistMoviesSubtitle,
      tvMessage: locale.noWatchlistTvShowsSubtitle,
      movieActionLabel: locale.exploreMovies,
      tvActionLabel: locale.exploreTvShows,
      iconColor: colors.governorBayApprox,
      onExploreMovies: onExploreTap,
      onExploreTvShows: onExploreTap,
    );
  }
}
