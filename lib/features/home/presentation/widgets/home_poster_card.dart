import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/favorite_toggle_badge.dart';
import 'package:popular_movies/core/widgets/media_poster_image.dart';
import 'package:popular_movies/core/widgets/media_poster_tile.dart';
import 'package:popular_movies/core/widgets/media_rating_badge.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

/// Shared portrait poster card used by Home movies and popular TV shows.
class HomePosterCard extends StatelessWidget {
  const HomePosterCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.voteAverage,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
    required this.placeholderIcon,
    this.subtitle,
    this.voteCount,
    this.useAccentShadow = false,
    this.favoriteBadgeBuilder,
    this.trailingBadge,
  });

  final String? imageUrl;
  final String title;
  final String? subtitle;
  final double voteAverage;
  final int? voteCount;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final IconData placeholderIcon;
  final bool useAccentShadow;
  final WidgetBuilder? favoriteBadgeBuilder;
  final Widget? trailingBadge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final resolvedSubtitle = subtitle?.trim();

    return PressScale(
      child: Semantics(
        button: true,
        label: title,
        child: GestureDetector(
          onTap: onTap,
          child: MediaPosterTile(
            imageUrl: imageUrl,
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
                  placeholderIcon,
                  size: dimens.dim32,
                  color: colors.scrimForeground.withValues(alpha: 0.4),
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
                    Flexible(
                      child: MediaRatingBadge(
                        voteAverage: voteAverage,
                        voteCount: voteCount,
                        blurred: true,
                      ),
                    ),
                    SizedBox(width: dimens.dim6),
                    favoriteBadgeBuilder?.call(context) ??
                        FavoriteToggleBadge(
                          isFavorite: isFavorite,
                          onTap: onFavoriteTap,
                          size: dimens.dim32,
                          iconSize: dimens.dim18,
                          inactiveColor: colors.scrimForeground,
                          semanticLabel: AppLocalizations.of(
                            context,
                          )?.favoriteTitle(title),
                        ),
                  ],
                ),
              ),
              if (trailingBadge != null)
                PositionedDirectional(
                  end: dimens.dim8,
                  bottom: dimens.dim30,
                  child: trailingBadge!,
                ),
              PositionedDirectional(
                start: dimens.dim8,
                end: dimens.dim8,
                bottom: dimens.dim8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: typography.smallSemiBold.copyWith(
                        color: colors.scrimForeground,
                      ),
                    ),
                    if (resolvedSubtitle != null &&
                        resolvedSubtitle.isNotEmpty) ...[
                      SizedBox(height: dimens.dim2),
                      Text(
                        resolvedSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: typography.xSmallRegular.copyWith(
                          color: colors.scrimForeground.withValues(alpha: 0.8),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
