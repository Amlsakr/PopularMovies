import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/features/watchlist/domain/mappers/watchlist_media_mappers.dart';
import 'package:popular_movies/features/watchlist/presentation/widgets/watchlist_toggle_badge.dart';

import '../../domain/entities/movie.dart';
import 'home_poster_card.dart';

class PopularMovieCard extends StatelessWidget {
  const PopularMovieCard({
    super.key,
    required this.movie,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
    this.useAccentShadow = false,
    this.favoriteBadgeBuilder,
  });

  final Movie movie;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final bool useAccentShadow;
  final WidgetBuilder? favoriteBadgeBuilder;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final colors = context.colors;

    return HomePosterCard(
      imageUrl: movie.posterUrl,
      title: movie.title,
      voteAverage: movie.voteAverage,
      isFavorite: isFavorite,
      onTap: onTap,
      onFavoriteTap: onFavoriteTap,
      placeholderIcon: Icons.movie_outlined,
      useAccentShadow: useAccentShadow,
      favoriteBadgeBuilder: favoriteBadgeBuilder,
      trailingBadge: WatchlistToggleBadge(
        mediaType: MediaType.movie,
        mediaId: movie.id,
        title: movie.title,
        size: dimens.dim28,
        iconSize: dimens.dim15,
        inactiveColor: colors.scrimForeground,
        usePressScale: true,
        item: movie.toWatchlistMedia(),
      ),
    );
  }
}
