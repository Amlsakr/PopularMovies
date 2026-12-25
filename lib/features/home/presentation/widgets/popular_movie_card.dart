import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/details/media_rating_badge.dart';
import 'package:popular_movies/core/widgets/favorite_toggle_badge.dart';
import 'package:popular_movies/core/widgets/media_poster_image.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';

import '../../domain/entities/movie.dart';

class PopularMovieCard extends StatelessWidget {
  const PopularMovieCard({
    super.key,
    required this.movie,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
    this.useAccentShadow = false,
  });

  final Movie movie;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final bool useAccentShadow;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final colorScheme = Theme.of(context).colorScheme;
    final shadowColor = useAccentShadow
        ? colors.crimsonApprox.withValues(
            alpha: AppConstants.accentShadowOpacity,
          )
        : colors.cardShadow;

    return PressScale(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: dimens.dim150,
          height: dimens.dim200,
          decoration: BoxDecoration(
            color: colors.scrimOverlay,
            borderRadius: BorderRadius.circular(dimens.dim22),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                blurRadius: dimens.dim26,
                spreadRadius: -dimens.dim8,
                offset: Offset(0, dimens.dim16),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(dimens.dim22),
            child: Stack(
              fit: StackFit.expand,
              children: [
                MediaPosterImage(
                  imageUrl: movie.posterUrl,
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
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.55, 1.0],
                          colors: [
                            Colors.transparent,
                            colors.scrimOverlay,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: dimens.dim8,
                  left: dimens.dim8,
                  right: dimens.dim8,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      MediaRatingBadge(
                        voteAverage: movie.voteAverage,
                        blurred: true,
                      ),
                      FavoriteToggleBadge(
                        isFavorite: isFavorite,
                        onTap: onFavoriteTap,
                        size: dimens.dim32,
                        iconSize: dimens.dim18,
                        inactiveColor: colorScheme.onPrimary,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: dimens.dim8,
                  right: dimens.dim8,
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
        ),
      ),
    );
  }
}
