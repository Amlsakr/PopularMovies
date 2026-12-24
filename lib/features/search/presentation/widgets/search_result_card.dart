import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/utils/formatters/runtime_formatter.dart';
import 'package:popular_movies/core/widgets/app_shimmer.dart';
import 'package:popular_movies/core/widgets/favorite_toggle_badge.dart';
import 'package:popular_movies/core/widgets/media_poster_image.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';

import '../../domain/entities/search_media_type.dart';
import '../../domain/entities/search_result_item.dart';

class SearchResultCard extends StatelessWidget {
  const SearchResultCard({
    super.key,
    required this.item,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
  });

  final SearchResultItem item;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  String get _mediaAndYearLabel {
    final mediaBadge = switch (item.mediaType) {
      SearchMediaType.movie => AppString.searchBadgeMovie,
      SearchMediaType.tv => AppString.searchBadgeTvShow,
    };
    final year = item.releaseYear;
    if (year == null || year.isEmpty) return mediaBadge;
    return '$mediaBadge${AppString.middleDotSeparator}$year';
  }

  String get _overviewText {
    final trimmed = item.overview.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return switch (item.mediaType) {
      SearchMediaType.movie => AppString.noOverviewAvailable,
      SearchMediaType.tv => AppString.noTvOverviewAvailable,
    };
  }

  (IconData, String)? _resolveFooterMetadata() {
    final formattedRuntime = RuntimeFormatter.formatOrNull(item.runtimeMinutes);
    if (formattedRuntime != null) {
      return (Icons.schedule_rounded, formattedRuntime);
    }

    final seasons = item.seasonsCount;
    if (seasons != null && seasons > 0) {
      final suffix = seasons == 1
          ? AppString.seasonSingularSuffix
          : AppString.seasonsPluralSuffix;
      return (Icons.schedule_rounded, '$seasons$suffix');
    }

    final reviews = CompactNumberFormatter.formatReviewCount(item.voteCount);
    final lang = item.originalLanguage?.trim().toUpperCase();
    final parts = <String>[
      if (reviews.isNotEmpty) reviews,
      if (lang != null && lang.isNotEmpty) lang,
    ];
    if (parts.isEmpty) return null;
    return (
      Icons.people_outline_rounded,
      parts.join(AppString.middleDotSeparator),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final visibleGenres = item.genres
        .where((g) => g.name.trim().isNotEmpty)
        .toList(growable: false);
    final footerMeta = _resolveFooterMetadata();

    return PressScale(
      child: Semantics(
        button: true,
        label: item.title.isNotEmpty ? item.title : AppString.notAvailable,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
        child: Container(
          padding: EdgeInsets.all(dimens.dim12),
          decoration: BoxDecoration(
            color: colors.porcelainApprox,
            borderRadius: BorderRadius.circular(dimens.dim18),
            border: Border.all(
              color: colors.outlineVariant.withValues(
                alpha: AppConstants.cardBorderOpacity,
              ),
              width: dimens.dim1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ResultPosterThumbnail(
                posterUrl: item.posterUrl,
                title: item.title,
                mediaType: item.mediaType,
                isFavorite: isFavorite,
                onFavoriteTap: onFavoriteTap,
              ),
              SizedBox(width: dimens.dim16),
              Expanded(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: dimens.dim144),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: dimens.dim2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    _mediaAndYearLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: typography.xSmallMedium.copyWith(
                                      color: colors.governorBayApprox,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(width: dimens.dim8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.star_rounded,
                                      size: dimens.dim14,
                                      color: colors.governorBayApprox,
                                    ),
                                    SizedBox(width: dimens.dim4),
                                    Text(
                                      item.voteCount > 0
                                          ? CompactNumberFormatter.formatRating(
                                              item.voteAverage,
                                            )
                                          : AppString.notAvailable,
                                      style: typography.xSmallSemiBold.copyWith(
                                        color: colors.mirageApprox,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: dimens.dim4),
                            Text(
                              item.title.isNotEmpty
                                  ? item.title
                                  : AppString.notAvailable,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: typography.mediumSemiBold.copyWith(
                                color: colors.mirageApprox,
                                height: 1.25,
                              ),
                            ),
                            SizedBox(height: dimens.dim4),
                            Text(
                              _overviewText,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: typography.xSmallRegular.copyWith(
                                color: colors.rhinoApprox,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                        if (visibleGenres.isNotEmpty || footerMeta != null)
                          Padding(
                            padding: EdgeInsets.only(top: dimens.dim8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (visibleGenres.isNotEmpty)
                                  Wrap(
                                    spacing: dimens.dim4,
                                    runSpacing: dimens.dim4,
                                    children: [
                                      for (final genre in visibleGenres)
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: dimens.dim8,
                                            vertical: dimens.dim2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colorScheme.surface,
                                            borderRadius: BorderRadius.circular(
                                              dimens.dim32,
                                            ),
                                            border: Border.all(
                                              color: colors.outlineVariant,
                                              width: dimens.dim1,
                                            ),
                                          ),
                                          child: Text(
                                            genre.name,
                                            style: typography.xSmallMedium
                                                .copyWith(
                                                  color: colors.rhinoApprox,
                                                ),
                                          ),
                                        ),
                                    ],
                                  ),
                                if (visibleGenres.isNotEmpty &&
                                    footerMeta != null)
                                  SizedBox(height: dimens.dim6),
                                if (footerMeta != null)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        footerMeta.$1,
                                        size: dimens.dim15,
                                        color: colors.rhinoApprox,
                                      ),
                                      SizedBox(width: dimens.dim4),
                                      Flexible(
                                        child: Text(
                                          footerMeta.$2,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: typography.xSmallMedium
                                              .copyWith(
                                                color: colors.rhinoApprox,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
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

class _ResultPosterThumbnail extends StatelessWidget {
  const _ResultPosterThumbnail({
    required this.posterUrl,
    required this.title,
    required this.mediaType,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  final String? posterUrl;
  final String title;
  final SearchMediaType mediaType;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final fallbackIcon = switch (mediaType) {
      SearchMediaType.movie => Icons.movie_outlined,
      SearchMediaType.tv => Icons.live_tv_rounded,
    };

    Widget buildFallback() => MediaGradientFallback(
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

    return Container(
      width: dimens.dim96,
      height: dimens.dim144,
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(dimens.dim15),
        boxShadow: [
          BoxShadow(
            color: colors.navBarShadow,
            blurRadius: dimens.dim8,
            offset: Offset(0, dimens.dim2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(dimens.dim15),
        child: Stack(
          fit: StackFit.expand,
          children: [
            MediaPosterImage(
              imageUrl: posterUrl,
              fallbackBuilder: (_) => buildFallback(),
              placeholderBuilder: (_) => ColoredBox(
                color: colors.surfaceContainer,
                child: Center(
                  child: Icon(
                    fallbackIcon,
                    size: dimens.dim26,
                    color: colors.outline,
                  ),
                ),
              ),
            ),
            Positioned(
              top: dimens.dim8,
              right: dimens.dim8,
              child: PressScale(
                scale: AppConstants.iconButtonPressScale,
                child: FavoriteToggleBadge(
                  isFavorite: isFavorite,
                  onTap: onFavoriteTap,
                  size: dimens.dim28,
                  iconSize: dimens.dim15,
                  switchDuration: AppConstants.iconSwitchDuration,
                  semanticLabel: '${AppString.favoritePrefix}$title',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SearchResultCardShimmer extends StatelessWidget {
  const SearchResultCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;

    Widget bar({required double width, required double height, double? radius}) =>
        ShimmerBox(width: width, height: height, radius: radius);

    final card = Container(
      padding: EdgeInsets.all(dimens.dim12),
      decoration: BoxDecoration(
        color: colors.porcelainApprox,
        borderRadius: BorderRadius.circular(dimens.dim18),
        border: Border.all(
          color: colors.outlineVariant.withValues(
            alpha: AppConstants.cardBorderOpacity,
          ),
          width: dimens.dim1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: dimens.dim96,
            height: dimens.dim144,
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: BorderRadius.circular(dimens.dim15),
            ),
          ),
          SizedBox(width: dimens.dim16),
          Expanded(
            child: SizedBox(
              height: dimens.dim144,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          bar(width: dimens.dim74, height: dimens.dim12),
                          bar(width: dimens.dim37, height: dimens.dim12),
                        ],
                      ),
                      SizedBox(height: dimens.dim10),
                      bar(width: dimens.dim150, height: dimens.dim16),
                      SizedBox(height: dimens.dim8),
                      bar(width: double.infinity, height: dimens.dim10),
                      SizedBox(height: dimens.dim6),
                      bar(width: dimens.dim126, height: dimens.dim10),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          bar(
                            width: dimens.dim63,
                            height: dimens.dim20,
                            radius: dimens.dim32,
                          ),
                          SizedBox(width: dimens.dim6),
                          bar(
                            width: dimens.dim52,
                            height: dimens.dim20,
                            radius: dimens.dim32,
                          ),
                        ],
                      ),
                      SizedBox(height: dimens.dim8),
                      bar(width: dimens.dim64, height: dimens.dim12),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    return AppShimmer(child: card);
  }
}
