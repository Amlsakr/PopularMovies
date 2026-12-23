import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/formatters/string_helpers.dart';

import 'media_details_hero_layout.dart';
import 'media_rating_badge.dart';

class MediaDetailsHeroHeader extends StatelessWidget {
  const MediaDetailsHeroHeader({
    super.key,
    required this.title,
    required this.voteAverage,
    required this.voteCount,
    this.posterUrl,
    this.backdropUrl,
    this.year,
    this.status = '',
    this.tagline = '',
    this.subtitle,
    this.adult = false,
    this.fallbackIcon = Icons.movie_outlined,
  });

  final String title;
  final double voteAverage;
  final int voteCount;
  final String? posterUrl;
  final String? backdropUrl;
  final String? year;
  final String status;
  final String tagline;
  final String? subtitle;
  final bool adult;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final theme = Theme.of(context);
    final scaffoldColor = theme.scaffoldBackgroundColor;
    final heroImageUrl = backdropUrl ?? posterUrl;
    final yearAndStatus = joinNonEmpty([year ?? '', status]);
    final displayTitle = title.trim().isNotEmpty
        ? title.trim()
        : AppString.notAvailable;
    final trimmedTagline = tagline.trim();
    final trimmedSubtitle = subtitle?.trim() ?? '';

    return MediaDetailsHeroLayout(
      backdrop: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: _BackdropImage(
              imageUrl: heroImageUrl,
              fallbackIcon: fallbackIcon,
            ),
          ),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: AppConstants.heroBackdropGradientStops,
                  colors: [
                    colors.scrimOverlay.withValues(
                      alpha: AppConstants.backdropTopScrimOpacity,
                    ),
                    Colors.transparent,
                    scaffoldColor.withValues(
                      alpha: AppConstants.backdropBottomFadeOpacity,
                    ),
                    scaffoldColor,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      poster: ExcludeSemantics(
        child: _PosterCard(
          posterUrl: posterUrl,
          borderColor: scaffoldColor,
          fallbackIcon: fallbackIcon,
        ),
      ),
      info: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: dimens.dim8,
            runSpacing: dimens.dim6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              MediaRatingBadge(
                voteAverage: voteAverage,
                voteCount: voteCount,
              ),
              if (yearAndStatus.isNotEmpty)
                Text(
                  yearAndStatus,
                  style: typography.xSmallSemiBold.copyWith(
                    color: colors.rhinoApprox,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              if (adult)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: dimens.dim8,
                    vertical: dimens.dim2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.crimsonApprox.withValues(
                      alpha: AppConstants.adultBadgeBackgroundOpacity,
                    ),
                    borderRadius: BorderRadius.circular(dimens.dim32),
                  ),
                  child: Text(
                    AppString.adultBadge,
                    style: typography.xSmallSemiBold.copyWith(
                      color: colors.crimsonApprox,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: dimens.dim6),
          Text(
            displayTitle,
            maxLines: AppConstants.heroTitleMaxLines,
            overflow: TextOverflow.ellipsis,
            style: typography.xxLargeBold.copyWith(
              color: colors.mirageApprox,
              height: AppConstants.headlineLineHeight,
            ),
          ),
          if (trimmedTagline.isNotEmpty) ...[
            SizedBox(height: dimens.dim4),
            Text(
              trimmedTagline,
              maxLines: AppConstants.heroTaglineMaxLines,
              overflow: TextOverflow.ellipsis,
              style: typography.xSmallSemiBold.copyWith(
                color: colors.governorBayApprox,
              ),
            ),
          ],
          if (trimmedSubtitle.isNotEmpty) ...[
            SizedBox(height: dimens.dim4),
            Text(
              trimmedSubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: typography.xSmallSemiBold.copyWith(
                color: colors.rhinoApprox,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroFallbackGradient extends StatelessWidget {
  const _HeroFallbackGradient({this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.chambrayApprox, colors.scrimOverlay],
        ),
      ),
      child: child,
    );
  }
}

class _HeroImagePlaceholder extends StatelessWidget {
  const _HeroImagePlaceholder({
    required this.fallbackIcon,
    required this.iconSize,
  });

  final IconData fallbackIcon;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ColoredBox(
      color: colors.surfaceContainer,
      child: Center(
        child: Icon(
          fallbackIcon,
          size: iconSize,
          color: colors.mutedText.withValues(
            alpha: AppConstants.shimmerHighlightOpacity,
          ),
        ),
      ),
    );
  }
}

class _BackdropImage extends StatelessWidget {
  const _BackdropImage({required this.imageUrl, required this.fallbackIcon});

  final String? imageUrl;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) {
      return const _HeroFallbackGradient();
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, url) => ColoredBox(
        color: context.colors.surfaceContainer,
      ),
      errorWidget: (context, url, error) => const _HeroFallbackGradient(),
    );
  }
}

class _PosterCard extends StatelessWidget {
  const _PosterCard({
    required this.posterUrl,
    required this.borderColor,
    required this.fallbackIcon,
  });

  final String? posterUrl;
  final Color borderColor;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final innerRadius = (dimens.dim15 - dimens.dim4).clamp(
      0.0,
      double.infinity,
    );

    Widget buildFallback() => _HeroFallbackGradient(
      child: Center(
        child: Icon(
          fallbackIcon,
          size: dimens.dim28,
          color: colors.scrimForeground.withValues(
            alpha: AppConstants.posterFallbackIconOpacity,
          ),
        ),
      ),
    );

    final url = posterUrl;

    return Container(
      width: dimens.dim112,
      height: dimens.dim160,
      decoration: BoxDecoration(
        color: colors.scrimOverlay,
        borderRadius: BorderRadius.circular(dimens.dim15),
        border: Border.all(color: borderColor, width: dimens.dim4),
        boxShadow: [
          BoxShadow(
            color: colors.cardShadow,
            blurRadius: dimens.dim26,
            spreadRadius: -dimens.dim8,
            offset: Offset(0, dimens.dim16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(innerRadius),
        child: (url == null || url.isEmpty)
            ? buildFallback()
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (context, url) => _HeroImagePlaceholder(
                  fallbackIcon: fallbackIcon,
                  iconSize: dimens.dim28,
                ),
                errorWidget: (context, url, error) => buildFallback(),
              ),
      ),
    );
  }
}
