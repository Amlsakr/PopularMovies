import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/utils/formatters/localized_metadata.dart';
import 'package:popular_movies/core/utils/formatters/runtime_formatter.dart';
import 'package:popular_movies/core/widgets/app_pill_button.dart';
import 'package:popular_movies/core/widgets/app_shimmer.dart';
import 'package:popular_movies/core/widgets/app_surface_card.dart';
import 'package:popular_movies/core/widgets/favorite_toggle_badge.dart';
import 'package:popular_movies/core/widgets/media_poster_tile.dart';
import 'package:popular_movies/core/widgets/media_rating_badge.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class MediaListCard extends StatelessWidget {
  const MediaListCard({
    super.key,
    required this.mediaType,
    required this.title,
    required this.overview,
    required this.onTap,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.posterUrl,
    this.releaseYear,
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.genres = const [],
    this.originalLanguage,
    this.runtimeMinutes,
    this.seasonsCount,
    this.favoriteSemanticLabel,
    this.favoriteBadgeBuilder,
    this.trailingBadgeBuilder,
  });

  final MediaType mediaType;
  final String title;
  final String overview;
  final String? posterUrl;
  final String? releaseYear;
  final double voteAverage;
  final int voteCount;
  final List<Genre> genres;
  final String? originalLanguage;
  final int? runtimeMinutes;
  final int? seasonsCount;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteTap;
  final String? favoriteSemanticLabel;
  final WidgetBuilder? favoriteBadgeBuilder;
  final WidgetBuilder? trailingBadgeBuilder;

  String _mediaAndYearLabel(AppLocalizations locale) {
    final mediaBadge = switch (mediaType) {
      MediaType.movie => locale.searchBadgeMovie,
      MediaType.tv => locale.searchBadgeTvShow,
    };
    final year = locale.yearLabel(releaseYear);
    if (year == null || year.isEmpty) return mediaBadge;
    return '$mediaBadge${locale.middleDotSeparator}$year';
  }

  String _overviewText(AppLocalizations locale) {
    final trimmed = overview.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return switch (mediaType) {
      MediaType.movie => locale.noOverviewAvailable,
      MediaType.tv => locale.noTvOverviewAvailable,
    };
  }

  (IconData, String)? _resolveFooterMetadata(AppLocalizations locale) {
    final formattedRuntime = RuntimeFormatter.formatOrNull(
      runtimeMinutes,
      locale: locale,
    );
    if (formattedRuntime != null) {
      return (Icons.schedule_rounded, formattedRuntime);
    }

    final seasons = seasonsCount;
    if (seasons != null && seasons > 0) {
      return (Icons.schedule_rounded, locale.seasonsCount(seasons));
    }

    final reviews = CompactNumberFormatter.formatReviewCount(
      voteCount,
      locale: locale,
    );
    final lang = originalLanguage?.trim().toUpperCase();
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
    final visibleGenres = genres
        .where((g) => g.name.trim().isNotEmpty)
        .toList(growable: false);
    final locale = AppLocalizations.of(context)!;
    final footerMeta = _resolveFooterMetadata(locale);

    return PressScale(
      child: Semantics(
        button: true,
        label: title.isNotEmpty ? title : locale.notAvailable,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: AppSurfaceCard(
            padding: EdgeInsets.all(dimens.dim12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MediaListPosterThumbnail(
                  posterUrl: posterUrl,
                  title: title,
                  mediaType: mediaType,
                  isFavorite: isFavorite,
                  onFavoriteTap: onFavoriteTap,
                  favoriteSemanticLabel: favoriteSemanticLabel,
                  favoriteBadgeBuilder: favoriteBadgeBuilder,
                  trailingBadgeBuilder: trailingBadgeBuilder,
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
                                    voteAverage: voteAverage,
                                    voteCount: voteCount,
                                    iconColor: colors.governorBayApprox,
                                    textColor: colors.mirageApprox,
                                  ),
                                ],
                              ),
                              SizedBox(height: dimens.dim4),
                              Text(
                                title.isNotEmpty ? title : locale.notAvailable,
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

class _MediaListPosterThumbnail extends StatelessWidget {
  const _MediaListPosterThumbnail({
    required this.posterUrl,
    required this.title,
    required this.mediaType,
    required this.isFavorite,
    required this.onFavoriteTap,
    this.favoriteSemanticLabel,
    this.favoriteBadgeBuilder,
    this.trailingBadgeBuilder,
  });

  final String? posterUrl;
  final String title;
  final MediaType mediaType;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final String? favoriteSemanticLabel;
  final WidgetBuilder? favoriteBadgeBuilder;
  final WidgetBuilder? trailingBadgeBuilder;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final fallbackIcon = switch (mediaType) {
      MediaType.movie => Icons.movie_outlined,
      MediaType.tv => Icons.live_tv_rounded,
    };
    final locale = AppLocalizations.of(context)!;

    return MediaPosterTile(
      imageUrl: posterUrl,
      width: dimens.dim96,
      height: dimens.dim144,
      fallbackIcon: fallbackIcon,
      boxShadow: [
        BoxShadow(
          color: colors.navBarShadow,
          blurRadius: dimens.dim8,
          offset: Offset(0, dimens.dim2),
        ),
      ],
      overlay: [
        PositionedDirectional(
          top: dimens.dim8,
          end: dimens.dim8,
          child:
              favoriteBadgeBuilder?.call(context) ??
              FavoriteToggleBadge(
                isFavorite: isFavorite,
                onTap: onFavoriteTap ?? () {},
                size: dimens.dim28,
                iconSize: dimens.dim15,
                switchDuration: AppConstants.iconSwitchDuration,
                usePressScale: true,
                semanticLabel:
                    favoriteSemanticLabel ?? locale.favoriteTitle(title),
              ),
        ),
        if (trailingBadgeBuilder != null)
          PositionedDirectional(
            bottom: dimens.dim8,
            end: dimens.dim8,
            child: trailingBadgeBuilder!(context),
          ),
      ],
    );
  }
}

class MediaListCardShimmer extends StatelessWidget {
  const MediaListCardShimmer({super.key});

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
