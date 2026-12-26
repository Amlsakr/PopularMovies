import 'package:popular_movies/core/utils/formatters/localized_metadata.dart';
import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/utils/formatters/runtime_formatter.dart';
import 'package:popular_movies/core/widgets/app_pill_button.dart';
import 'package:popular_movies/core/widgets/app_shimmer.dart';
import 'package:popular_movies/core/widgets/app_surface_card.dart';
import 'package:popular_movies/core/widgets/media_rating_badge.dart';
import 'package:popular_movies/core/widgets/favorite_toggle_badge.dart';
import 'package:popular_movies/core/widgets/media_poster_image.dart';
import 'package:popular_movies/core/widgets/media_poster_tile.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';

import '../../../../l10n/app_localizations.dart';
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

  String _mediaAndYearLabel(AppLocalizations locale) {
    final mediaBadge = switch (item.mediaType) {
      SearchMediaType.movie => locale.searchBadgeMovie,
      SearchMediaType.tv => locale.searchBadgeTvShow,
    };
    final year = locale.yearLabel(item.releaseYear);
    if (year == null || year.isEmpty) return mediaBadge;
    return '$mediaBadge${locale.middleDotSeparator}$year';
  }

  String _overviewText(AppLocalizations locale) {
    final trimmed = item.overview.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return switch (item.mediaType) {
      SearchMediaType.movie => locale.noOverviewAvailable,
      SearchMediaType.tv => locale.noTvOverviewAvailable,
    };
  }

  (IconData, String)? _resolveFooterMetadata(AppLocalizations locale) {
    final formattedRuntime = RuntimeFormatter.formatOrNull(
      item.runtimeMinutes,
      locale: locale,
    );
    if (formattedRuntime != null) {
      return (Icons.schedule_rounded, formattedRuntime);
    }

    final seasons = item.seasonsCount;
    if (seasons != null && seasons > 0) {
      return (Icons.schedule_rounded, locale.seasonsCount(seasons));
    }

    final reviews = CompactNumberFormatter.formatReviewCount(
      item.voteCount,
      locale: locale,
    );
    final lang = item.originalLanguage?.trim().toUpperCase();
    final parts = <String>[
      if (reviews.isNotEmpty) reviews,
      if (lang != null && lang.isNotEmpty) lang,
    ];
    if (parts.isEmpty) return null;
    return (
      Icons.people_outline_rounded,
      parts.join(locale.middleDotSeparator),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final visibleGenres = item.genres
        .where((g) => g.name.trim().isNotEmpty)
        .toList(growable: false);
    final locale = AppLocalizations.of(context)!;
    final footerMeta = _resolveFooterMetadata(locale);

    return PressScale(
      child: Semantics(
        button: true,
        label: item.title.isNotEmpty ? item.title : locale.notAvailable,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: AppSurfaceCard(
            padding: EdgeInsets.all(dimens.dim12),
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      _mediaAndYearLabel(locale),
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
                                  MediaRatingLabel(
                                    voteAverage: item.voteAverage,
                                    voteCount: item.voteCount,
                                    iconColor: colors.governorBayApprox,
                                    textColor: colors.mirageApprox,
                                  ),
                                ],
                              ),
                              SizedBox(height: dimens.dim4),
                              Text(
                                item.title.isNotEmpty
                                    ? item.title
                                    : locale.notAvailable,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: typography.mediumSemiBold.copyWith(
                                  color: colors.mirageApprox,
                                  height: 1.25,
                                ),
                              ),
                              SizedBox(height: dimens.dim4),
                              Text(
                                _overviewText(locale),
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
                                          AppPillButton(
                                            label: genre.name,
                                            borderRadius: dimens.dim32,
                                            padding: EdgeInsets.symmetric(
                                              horizontal: dimens.dim8,
                                              vertical: dimens.dim2,
                                            ),
                                            textStyle: typography.xSmallMedium,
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
    final locale = AppLocalizations.of(context)!;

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

    return MediaPosterTile(
      imageUrl: posterUrl,
      width: dimens.dim96,
      height: dimens.dim144,
      boxShadow: [
        BoxShadow(
          color: colors.navBarShadow,
          blurRadius: dimens.dim8,
          offset: Offset(0, dimens.dim2),
        ),
      ],
      fallbackBuilder: (_) => buildFallback(),
      placeholderBuilder: (_) => ColoredBox(
        color: colors.surfaceContainer,
        child: Center(
          child: Icon(fallbackIcon, size: dimens.dim26, color: colors.outline),
        ),
      ),
      overlay: [
        PositionedDirectional(
          top: dimens.dim8,
          end: dimens.dim8,
          child: PressScale(
            scale: AppConstants.iconButtonPressScale,
            child: FavoriteToggleBadge(
              isFavorite: isFavorite,
              onTap: onFavoriteTap,
              size: dimens.dim28,
              iconSize: dimens.dim15,
              switchDuration: AppConstants.iconSwitchDuration,
              semanticLabel: locale.favoriteTitle(title),
            ),
          ),
        ),
      ],
    );
  }
}

class SearchResultCardShimmer extends StatelessWidget {
  const SearchResultCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;

    Widget bar({
      required double width,
      required double height,
      double? radius,
    }) => ShimmerBox(width: width, height: height, radius: radius);

    final card = AppSurfaceCard(
      padding: EdgeInsets.all(dimens.dim12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(
            width: dimens.dim96,
            height: dimens.dim144,
            radius: dimens.dim15,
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
