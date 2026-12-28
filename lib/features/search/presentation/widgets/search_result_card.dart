import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/media_list_card.dart';
import 'package:popular_movies/core/widgets/watchlist_toggle_badge.dart';
import 'package:popular_movies/features/watchlist/domain/entities/watchlist_media.dart';

import '../../domain/entities/search_result_item.dart';

class SearchResultCard extends StatelessWidget {
  const SearchResultCard({
    super.key,
    required this.item,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
    this.favoriteBadgeBuilder,
  });

  final SearchResultItem item;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final WidgetBuilder? favoriteBadgeBuilder;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    return MediaListCard(
      mediaType: item.mediaType,
      title: item.title,
      overview: item.overview,
      posterUrl: item.posterUrl,
      releaseYear: item.releaseYear,
      voteAverage: item.voteAverage,
      voteCount: item.voteCount,
      genres: item.genres,
      originalLanguage: item.originalLanguage,
      runtimeMinutes: item.runtimeMinutes,
      seasonsCount: item.seasonsCount,
      isFavorite: isFavorite,
      onTap: onTap,
      onFavoriteTap: onFavoriteTap,
      favoriteBadgeBuilder: favoriteBadgeBuilder,
      trailingBadgeBuilder: (_) => WatchlistToggleBadge(
        mediaType: item.mediaType,
        mediaId: item.id,
        title: item.title,
        size: dimens.dim28,
        iconSize: dimens.dim15,
        switchDuration: AppConstants.iconSwitchDuration,
        usePressScale: true,
        item: WatchlistMedia(
          id: item.id,
          mediaType: item.mediaType,
          title: item.title,
          overview: item.overview,
          posterUrl: item.posterUrl,
          backdropUrl: item.backdropUrl,
          releaseDate: item.releaseDate,
          voteAverage: item.voteAverage,
          voteCount: item.voteCount,
          genreIds: item.genreIds,
          genres: item.genres,
          originalLanguage: item.originalLanguage,
        ),
      ),
    );
  }
}

class SearchResultCardShimmer extends StatelessWidget {
  const SearchResultCardShimmer({super.key});

  @override
  Widget build(BuildContext context) => const MediaListCardShimmer();
}
