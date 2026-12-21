import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';

import '../../domain/entities/movie_details.dart';

class MovieDetailsHeroHeader extends StatelessWidget {
  const MovieDetailsHeroHeader({super.key, required this.details});

  final MovieDetails details;

  String _buildYearAndStatus() {
    final parts = <String>[
      if (details.releaseYear != null) details.releaseYear!,
      if (details.status.trim().isNotEmpty) details.status.trim(),
    ];
    return parts.join(AppString.middleDotSeparator);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final scaffoldColor = theme.scaffoldBackgroundColor;
    final topInset = MediaQuery.paddingOf(context).top;

    final backdropHeight = dimens.dim260 + topInset;
    final posterHeight = dimens.dim160;
    final overlap = dimens.dim64;
    final minTextAreaHeight = posterHeight - overlap;
    final heroImageUrl = details.backdropUrl ?? details.posterUrl;
    final yearAndStatus = _buildYearAndStatus();
    final tagline = details.tagline.trim();
    final ratingLabel = details.voteCount > 0
        ? details.voteAverage.toStringAsFixed(1)
        : AppString.notAvailable;

    return Stack(
      children: [
        SizedBox(
          height: backdropHeight,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(child: _BackdropImage(imageUrl: heroImageUrl)),
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.38, 0.86, 1.0],
                      colors: [
                        colors.scrimOverlay.withValues(alpha: 0.55),
                        Colors.transparent,
                        scaffoldColor.withValues(alpha: 0.88),
                        scaffoldColor,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: dimens.maxContentWidth),
            child: Padding(
              padding: EdgeInsets.only(
                top: backdropHeight - overlap,
                left: dimens.dim24,
                right: dimens.dim24,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: _PosterCard(
                      posterUrl: details.posterUrl,
                      borderColor: scaffoldColor,
                    ),
                  ),
                  SizedBox(width: dimens.dim16),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: overlap),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: minTextAreaHeight,
                        ),
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: Padding(
                            padding: EdgeInsets.only(bottom: dimens.dim4),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: dimens.dim8,
                                  runSpacing: dimens.dim6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: dimens.dim12,
                                        vertical: dimens.dim4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.governorBayApprox,
                                        borderRadius: BorderRadius.circular(
                                          dimens.dim32,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.star_rounded,
                                            size: dimens.dim14,
                                            color: colorScheme.onSecondary,
                                          ),
                                          SizedBox(width: dimens.dim4),
                                          Text(
                                            ratingLabel,
                                            style: typography.xSmallSemiBold
                                                .copyWith(
                                                  color:
                                                      colorScheme.onSecondary,
                                                  fontFeatures: const [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (yearAndStatus.isNotEmpty)
                                      Text(
                                        yearAndStatus,
                                        style: typography.xSmallSemiBold
                                            .copyWith(
                                              color: colors.rhinoApprox,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                      ),
                                    if (details.adult)
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: dimens.dim8,
                                          vertical: dimens.dim2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colors.crimsonApprox
                                              .withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(
                                            dimens.dim32,
                                          ),
                                        ),
                                        child: Text(
                                          AppString.adultBadge,
                                          style: typography.xSmallSemiBold
                                              .copyWith(
                                                color: colors.crimsonApprox,
                                              ),
                                        ),
                                      ),
                                  ],
                                ),
                                SizedBox(height: dimens.dim6),
                                Text(
                                  details.title,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: typography.xxLargeBold.copyWith(
                                    color: colors.mirageApprox,
                                    height: 1.2,
                                  ),
                                ),
                                if (tagline.isNotEmpty) ...[
                                  SizedBox(height: dimens.dim4),
                                  Text(
                                    tagline,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: typography.xSmallSemiBold.copyWith(
                                      color: colors.governorBayApprox,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BackdropImage extends StatelessWidget {
  const _BackdropImage({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final colorScheme = Theme.of(context).colorScheme;

    Widget buildFallback() => DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.chambrayApprox, colors.scrimOverlay],
        ),
      ),
    );

    final url = imageUrl;
    if (url == null || url.isEmpty) {
      return buildFallback();
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, url) => ColoredBox(
        color: colors.doveGrayApprox,
        child: Center(
          child: Icon(
            Icons.movie_outlined,
            size: dimens.dim40,
            color: colorScheme.onPrimary.withValues(alpha: 0.4),
          ),
        ),
      ),
      errorWidget: (context, url, error) => buildFallback(),
    );
  }
}

class _PosterCard extends StatelessWidget {
  const _PosterCard({required this.posterUrl, required this.borderColor});

  final String? posterUrl;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final colorScheme = Theme.of(context).colorScheme;

    Widget buildFallback() => DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.chambrayApprox, colors.scrimOverlay],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.movie_outlined,
          size: dimens.dim28,
          color: colorScheme.onPrimary.withValues(alpha: 0.7),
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
        borderRadius: BorderRadius.circular(dimens.dim12),
        child: (url == null || url.isEmpty)
            ? buildFallback()
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (context, url) => ColoredBox(
                  color: colors.doveGrayApprox,
                  child: Center(
                    child: Icon(
                      Icons.movie_outlined,
                      size: dimens.dim28,
                      color: colorScheme.onPrimary.withValues(alpha: 0.4),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => buildFallback(),
              ),
      ),
    );
  }
}
