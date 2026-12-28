import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/formatters/iso_date_parser.dart';
import 'package:popular_movies/core/utils/formatters/localized_metadata.dart';
import 'package:popular_movies/core/widgets/app_shimmer.dart';
import 'package:popular_movies/core/widgets/app_surface_card.dart';
import 'package:popular_movies/core/widgets/favorite_toggle_badge.dart';
import 'package:popular_movies/core/widgets/media_poster_tile.dart';
import 'package:popular_movies/core/widgets/media_rating_badge.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';
import 'package:popular_movies/core/widgets/watchlist_toggle_badge.dart';
import 'package:popular_movies/features/watchlist/domain/entities/watchlist_media.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class TvShowGridCard extends StatelessWidget {
  const TvShowGridCard({
    super.key,
    required this.show,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
    this.favoriteBadgeBuilder,
  });

  final TvShow show;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final WidgetBuilder? favoriteBadgeBuilder;

  String _metadata(AppLocalizations locale) {
    final year = locale.yearLabel(extractIsoYear(show.firstAirDate));
    final rawLang = show.originalLanguage?.trim();
    final lang = (rawLang != null && rawLang.isNotEmpty)
        ? locale.spokenLanguageLabel(
            rawLang,
            rawLang.toUpperCase(),
            rawLang.toUpperCase(),
          )
        : null;
    final parts = <String>[
      if (year != null && year.isNotEmpty) year,
      if (lang != null && lang.isNotEmpty) lang,
    ];
    if (parts.isEmpty) return locale.notAvailable;
    return parts.join(locale.middleDotSeparator);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final locale = AppLocalizations.of(context)!;
    final title = show.name.trim().isNotEmpty
        ? show.name.trim()
        : locale.notAvailable;

    return Stack(
      fit: StackFit.expand,
      children: [
        PressScale(
          child: Semantics(
            button: true,
            label: title,
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: AppSurfaceCard(
                padding: EdgeInsets.all(dimens.dim8),
                borderRadius: dimens.dim18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: MediaPosterTile(
                        imageUrl: show.posterUrl,
                        width: double.infinity,
                        height: double.infinity,
                        borderRadius: dimens.dim15,
                        backgroundColor: colors.surfaceContainer,
                        fallbackIcon: Icons.live_tv_rounded,
                        overlay: [
                          PositionedDirectional(
                            top: dimens.dim8,
                            start: dimens.dim8,
                            child: WatchlistToggleBadge(
                              mediaType: MediaType.tv,
                              mediaId: show.id,
                              title: title,
                              size: dimens.dim28,
                              iconSize: dimens.dim15,
                              inactiveColor: colorScheme.onPrimary,
                              switchDuration: AppConstants.iconSwitchDuration,
                              usePressScale: true,
                              item: WatchlistMedia(
                                id: show.id,
                                mediaType: MediaType.tv,
                                title: show.name,
                                overview: show.overview,
                                posterUrl: show.posterUrl,
                                backdropUrl: show.backdropUrl,
                                releaseDate: show.firstAirDate,
                                voteAverage: show.voteAverage,
                                voteCount: show.voteCount,
                                genreIds: show.genreIds,
                                originalLanguage: show.originalLanguage,
                              ),
                            ),
                          ),
                          PositionedDirectional(
                            bottom: dimens.dim8,
                            start: dimens.dim8,
                            end: dimens.dim8,
                            child: Align(
                              alignment: AlignmentDirectional.bottomStart,
                              child: MediaRatingBadge(
                                voteAverage: show.voteAverage,
                                voteCount: show.voteCount,
                                blurred: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: dimens.dim8),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: dimens.dim4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: typography.smallSemiBold.copyWith(
                              color: colors.mirageApprox,
                              height: 1.25,
                            ),
                          ),
                          SizedBox(height: dimens.dim2),
                          Text(
                            _metadata(locale),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: typography.xSmallMedium.copyWith(
                              color: colors.rhinoApprox,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        PositionedDirectional(
          top: dimens.dim16 + dimens.dim1,
          end: dimens.dim16 + dimens.dim1,
          child:
              favoriteBadgeBuilder?.call(context) ??
              FavoriteToggleBadge(
                isFavorite: isFavorite,
                onTap: onFavoriteTap,
                size: dimens.dim28,
                iconSize: dimens.dim15,
                inactiveColor: colorScheme.onPrimary,
                switchDuration: AppConstants.iconSwitchDuration,
                usePressScale: true,
                semanticLabel: locale.favoriteTitle(title),
              ),
        ),
      ],
    );
  }
}

class TvShowGridCardShimmer extends StatelessWidget {
  const TvShowGridCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;

    final card = AppSurfaceCard(
      padding: EdgeInsets.all(dimens.dim8),
      borderRadius: dimens.dim18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ShimmerBox(
              width: double.infinity,
              height: double.infinity,
              radius: dimens.dim15,
            ),
          ),
          SizedBox(height: dimens.dim8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: dimens.dim4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(
                  width: double.infinity,
                  height: dimens.dim14,
                  radius: dimens.dim6,
                ),
                SizedBox(height: dimens.dim6),
                ShimmerBox(
                  width: dimens.dim70,
                  height: dimens.dim10,
                  radius: dimens.dim4,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return AppShimmer(child: card);
  }
}
