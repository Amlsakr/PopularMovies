import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/utils/formatters/localized_metadata.dart';
import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/formatters/iso_date_parser.dart';
import 'package:popular_movies/core/utils/formatters/media_metadata_formatter.dart';
import 'package:popular_movies/core/widgets/app_shimmer.dart';
import 'package:popular_movies/core/widgets/entrance.dart';
import 'package:popular_movies/core/widgets/horizontal_media_list.dart';
import 'package:popular_movies/core/widgets/media_card_placeholder.dart';
import 'package:popular_movies/core/widgets/media_poster_tile.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';
import 'package:popular_movies/core/widgets/watchlist_toggle_badge.dart';
import 'package:popular_movies/features/watchlist/domain/entities/watchlist_media.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/tv_show.dart';
import '../bloc/home_state.dart';

class PopularTvShowsSection extends StatelessWidget {
  const PopularTvShowsSection({
    super.key,
    required this.shows,
    required this.status,
    required this.onSeeAllTap,
    required this.onShowTap,
    required this.baseDelay,
    required this.step,
    this.errorMessage,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.onLoadMore,
    this.onRetry,
  });

  final List<TvShow> shows;
  final HomeLoadStatus status;
  final String? errorMessage;
  final bool isLoadingMore;
  final bool hasMore;
  final VoidCallback? onLoadMore;
  final VoidCallback? onRetry;
  final VoidCallback onSeeAllTap;
  final ValueChanged<TvShow> onShowTap;
  final Duration baseDelay;
  final Duration step;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final typography = context.typography;
    final colors = context.colors;
    final locale = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Entrance(
          delay: baseDelay,
          offset: const Offset(0, 0.2),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  locale.popularTvShows,
                  style: typography.largeSemiBold.copyWith(
                    color: colors.mirageApprox,
                    letterSpacing: 0.2,
                  ),
                ),
                InkWell(
                  onTap: onSeeAllTap,
                  borderRadius: BorderRadius.circular(dimens.dim8),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: dimens.dim4,
                      vertical: dimens.dim4,
                    ),
                    child: Text(
                      locale.seeAll,
                      style: typography.smallSemiBold.copyWith(
                        color: colors.governorBayApprox,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: dimens.dim16),
        Entrance(
          delay: baseDelay + step,
          offset: const Offset(0, 0.2),
          child: SizedBox(height: dimens.dim134, child: _buildContent(context)),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    return HorizontalMediaList<TvShow>(
      items: shows,
      isLoading:
          status == HomeLoadStatus.initial || status == HomeLoadStatus.loading,
      errorMessage: status == HomeLoadStatus.failure
          ? (errorMessage ?? locale.failedToLoadTvShows)
          : null,
      emptyMessage: locale.noTvShowsFound,
      placeholderCount: 5,
      placeholderBuilder: (_) => const _TvShowCardPlaceholder(),
      itemBuilder: (context, show, index) => _TvShowCard(
        key: ValueKey<int>(show.id),
        show: show,
        useAccentShadow: index == 0,
        onTap: () => onShowTap(show),
      ),
      onRetry: onRetry,
      isLoadingMore: isLoadingMore,
      hasMore: hasMore,
      onLoadMore: onLoadMore,
      paginationThreshold: AppConstants.homeTvShowsPaginationScrollThreshold,
    );
  }
}

class _TvShowCard extends StatelessWidget {
  const _TvShowCard({
    super.key,
    required this.show,
    required this.onTap,
    this.useAccentShadow = false,
  });

  final TvShow show;
  final VoidCallback onTap;
  final bool useAccentShadow;

  String _metadata(AppLocalizations locale) {
    final year = extractIsoYear(show.firstAirDate);
    return MediaMetadataFormatter.formatYearAndRating(
      year: locale.yearLabel(year),
      locale: locale,
      rating: show.voteAverage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;

    Widget buildPlaceholder() => ColoredBox(
      color: colors.surfaceContainer,
      child: Icon(
        Icons.live_tv_rounded,
        size: dimens.dim24,
        color: colors.outline,
      ),
    );

    return PressScale(
      scale: AppConstants.shareButtonPressScale,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: dimens.dim80,
          child: Column(
            children: [
              MediaPosterTile(
                imageUrl: show.posterUrl,
                width: dimens.dim80,
                height: dimens.dim80,
                borderRadius: dimens.dim15,
                boxShadow: MediaPosterTile.cardShadow(
                  context,
                  useAccentShadow: useAccentShadow,
                ),
                placeholderBuilder: (_) => buildPlaceholder(),
                fallbackBuilder: (_) => buildPlaceholder(),
                overlay: [
                  PositionedDirectional(
                    top: 0,
                    end: 0,
                    child: SizedBox(
                      width: dimens.dim40,
                      height: dimens.dim40,
                      child: Align(
                        alignment: AlignmentDirectional.topEnd,
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            top: dimens.dim4,
                            end: dimens.dim4,
                          ),
                          child: WatchlistToggleBadge(
                            mediaType: MediaType.tv,
                            mediaId: show.id,
                            title: show.name,
                            size: dimens.dim24,
                            iconSize: dimens.dim14,
                            inactiveColor: Theme.of(
                              context,
                            ).colorScheme.onPrimary,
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
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: dimens.dim8),
              Text(
                show.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: typography.xSmallMedium.copyWith(
                  color: colors.mirageApprox,
                ),
              ),
              SizedBox(height: dimens.dim2),
              Text(
                _metadata(AppLocalizations.of(context)!),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: typography.xSmallRegular.copyWith(
                  color: colors.rhinoApprox,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TvShowCardPlaceholder extends StatelessWidget {
  const _TvShowCardPlaceholder();

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;

    final card = SizedBox(
      width: dimens.dim80,
      child: Column(
        children: [
          MediaCardPlaceholder(
            width: dimens.dim80,
            height: dimens.dim80,
            icon: Icons.live_tv_rounded,
            iconSize: dimens.dim24,
            borderRadius: dimens.dim15,
            enableShimmer: false,
          ),
          SizedBox(height: dimens.dim8),
          ShimmerBox(
            width: dimens.dim64,
            height: dimens.dim10,
            radius: dimens.dim6,
          ),
          SizedBox(height: dimens.dim6),
          ShimmerBox(
            width: dimens.dim45,
            height: dimens.dim8,
            radius: dimens.dim4,
          ),
        ],
      ),
    );

    return AppShimmer(child: card);
  }
}
