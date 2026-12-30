import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/features/watchlist/presentation/widgets/media_details_watchlist_actions_section.dart';
import 'package:popular_movies/features/watchlist/domain/entities/watchlist_media.dart';

import '../../../../l10n/app_localizations.dart';

class TvShowDetailsActionsSection extends StatelessWidget {
  const TvShowDetailsActionsSection({
    super.key,
    required this.tvId,
    required this.title,
    this.homepage,
    this.watchlistItem,
  });

  final int tvId;
  final String title;
  final String? homepage;
  final WatchlistMedia? watchlistItem;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    return MediaDetailsWatchlistActionsSection(
      mediaType: MediaType.tv,
      mediaId: tvId,
      title: title,
      fallbackTitle: locale.tvShowDetailsTitle,
      fallbackWebPrefix: locale.tmdbTvWebPrefix,
      shareTooltip: locale.shareTvShow,
      homepage: homepage,
      watchlistItem:
          watchlistItem ??
          WatchlistMedia(id: tvId, mediaType: MediaType.tv, title: title),
    );
  }
}
