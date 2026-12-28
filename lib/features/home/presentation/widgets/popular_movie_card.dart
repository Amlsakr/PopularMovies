import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/media_rating_badge.dart';
import 'package:popular_movies/core/widgets/favorite_toggle_badge.dart';
import 'package:popular_movies/core/widgets/media_poster_image.dart';
import 'package:popular_movies/core/widgets/media_poster_tile.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';
import 'package:popular_movies/core/widgets/watchlist_toggle_badge.dart';
import 'package:popular_movies/features/watchlist/domain/entities/watchlist_media.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import '../../domain/entities/movie.dart';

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
    final colors = context.colors;
    final dimens = context.dimens;
    final colorScheme = Theme.of(context).colorScheme;

    return PressScale(
      child: GestureDetector(
        onTap: onTap,
        child: MediaPosterTile(
          imageUrl: movie.posterUrl,
          width: dimens.dim150,
          height: dimens.dim200,
          borderRadius: dimens.dim22,
          backgroundColor: colors.scrimOverlay,
          boxShadow: MediaPosterTile.cardShadow(
            context,
            useAccentShadow: useAccentShadow,
          ),
          fallbackBuilder: (_) => MediaGradientFallback(
            gradientColors: useAccentShadow
                ? [colors.shirazApprox, colors.scrimOverlay]
                : [colors.chambrayApprox, colors.scrimOverlay],
          ),
          placeholderBuilder: (_) => ColoredBox(
            color: colors.doveGrayApprox,
            child: Center(
              child: Icon(
                Icons.movie_outlined,
                size: dimens.dim32,
                color: colorScheme.onPrimary.withValues(alpha: 0.4),
              ),
            ),
          ),
          overlay: [
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.55, 1.0],
                      colors: [Colors.transparent, colors.scrimOverlay],
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: dimens.dim8,
              start: dimens.dim8,
              end: dimens.dim8,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MediaRatingBadge(
                    voteAverage: movie.voteAverage,
                    blurred: true,
                  ),
                  favoriteBadgeBuilder?.call(context) ??
                      FavoriteToggleBadge(
                        isFavorite: isFavorite,
                        onTap: onFavoriteTap,
                        size: dimens.dim32,
                        iconSize: dimens.dim18,
                        inactiveColor: colorScheme.onPrimary,
                        semanticLabel: AppLocalizations.of(
                          context,
                        )?.favoriteTitle(movie.title),
                      ),
                ],
              ),
            ),
            PositionedDirectional(
              end: dimens.dim8,
              bottom: dimens.dim30,
              child: WatchlistToggleBadge(
                mediaType: MediaType.movie,
                mediaId: movie.id,
                title: movie.title,
                size: dimens.dim28,
                iconSize: dimens.dim15,
                inactiveColor: colorScheme.onPrimary,
                usePressScale: true,
                item: WatchlistMedia(
                  id: movie.id,
                  mediaType: MediaType.movie,
                  title: movie.title,
                  overview: movie.overview,
                  posterUrl: movie.posterUrl,
                  backdropUrl: movie.backdropUrl,
                  releaseDate: movie.releaseDate,
                  voteAverage: movie.voteAverage,
                  voteCount: movie.voteCount,
                  genreIds: movie.genreIds,
                  originalLanguage: movie.originalLanguage,
                ),
              ),
            ),
            PositionedDirectional(
              start: dimens.dim8,
              end: dimens.dim8,
              bottom: dimens.dim8,
              child: Text(
                movie.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.typography.smallSemiBold.copyWith(
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
