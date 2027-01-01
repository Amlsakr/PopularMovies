import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/features/watchlist/presentation/widgets/media_details_watchlist_actions_section.dart';
import 'package:popular_movies/features/watchlist/domain/entities/watchlist_media.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class MovieDetailsActionsSection extends StatelessWidget {
  const MovieDetailsActionsSection({
    super.key,
    required this.movieId,
    required this.title,
    this.homepage,
    this.watchlistItem,
  });

  final int movieId;
  final String title;
  final String? homepage;
  final WatchlistMedia? watchlistItem;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    return MediaDetailsWatchlistActionsSection(
      mediaType: MediaType.movie,
      mediaId: movieId,
      title: title,
      fallbackTitle: locale.movieDetailsTitle,
      fallbackWebPrefix: locale.tmdbMovieWebPrefix,
      shareTooltip: locale.shareMovie,
      homepage: homepage,
      watchlistItem:
          watchlistItem ??
          WatchlistMedia(
            id: movieId,
            mediaType: MediaType.movie,
            title: title,
          ),
    );
  }
}
