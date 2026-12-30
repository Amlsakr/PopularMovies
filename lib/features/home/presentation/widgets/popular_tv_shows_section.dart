import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/formatters/media_metadata_formatter.dart';
import 'package:popular_movies/core/widgets/entrance.dart';
import 'package:popular_movies/core/widgets/horizontal_media_list.dart';
import 'package:popular_movies/core/widgets/media_card_placeholder.dart';

import '../../../../l10n/app_localizations.dart';
import '../bloc/home_state.dart';
import 'home_poster_card.dart';

class PopularTvShowsSection extends StatelessWidget {
  const PopularTvShowsSection({
    super.key,
    required this.shows,
    required this.status,
    required this.onSeeAllTap,
    required this.onShowTap,
    required this.onFavoriteToggle,
    required this.baseDelay,
    required this.step,
    this.favoriteIds = const {},
    this.favoriteBadgeBuilder,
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
  final Set<int> favoriteIds;
  final VoidCallback onSeeAllTap;
  final ValueChanged<TvShow> onShowTap;
  final ValueChanged<TvShow> onFavoriteToggle;
  final Widget Function(BuildContext context, TvShow show)?
  favoriteBadgeBuilder;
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
                Expanded(
                  child: Text(
                    locale.popularTvShows,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: typography.largeSemiBold.copyWith(
                      color: colors.mirageApprox,
                      letterSpacing: context.letterSpacing(0.2),
                    ),
                  ),
                ),
                SizedBox(width: dimens.dim8),
                InkWell(
                  onTap: onSeeAllTap,
                  borderRadius: BorderRadius.circular(dimens.dim8),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: dimens.dim4,
                      vertical: dimens.dim4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          locale.seeAll,
                          style: typography.smallSemiBold.copyWith(
                            color: colors.governorBayApprox,
                          ),
                        ),
                        SizedBox(width: dimens.dim2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: dimens.dim16,
                          color: colors.governorBayApprox,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: dimens.dim12),
        Entrance(
          delay: baseDelay + step,
          offset: const Offset(0, 0.2),
          child: SizedBox(height: dimens.dim200, child: _buildContent(context)),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    final dimens = context.dimens;
    final locale = AppLocalizations.of(context)!;

    return HorizontalMediaList<TvShow>(
      items: shows,
      isLoading:
          status == HomeLoadStatus.initial || status == HomeLoadStatus.loading,
      errorMessage: status == HomeLoadStatus.failure
          ? (errorMessage ?? locale.failedToLoadTvShows)
          : null,
      emptyMessage: locale.noTvShowsFound,
      placeholderCount: 4,
      placeholderBuilder: (_) => MediaCardPlaceholder(
        width: dimens.dim150,
        height: dimens.dim200,
        icon: Icons.live_tv_rounded,
      ),
      itemBuilder: (context, show, index) {
        final title = show.name.trim().isNotEmpty
            ? show.name.trim()
            : locale.notAvailable;
        return HomePosterCard(
          key: ValueKey<int>(show.id),
          imageUrl: show.posterUrl,
          title: title,
          subtitle: MediaMetadataFormatter.formatYearAndLanguage(
            date: show.firstAirDate,
            languageCode: show.originalLanguage,
            locale: locale,
          ),
          voteAverage: show.voteAverage,
          voteCount: show.voteCount,
          isFavorite: favoriteIds.contains(show.id),
          useAccentShadow: index == 0,
          placeholderIcon: Icons.live_tv_rounded,
          onTap: () => onShowTap(show),
          onFavoriteTap: () => onFavoriteToggle(show),
          favoriteBadgeBuilder: favoriteBadgeBuilder == null
              ? null
              : (context) => favoriteBadgeBuilder!(context, show),
        );
      },
      onRetry: onRetry,
      isLoadingMore: isLoadingMore,
      hasMore: hasMore,
      onLoadMore: onLoadMore,
      paginationThreshold: AppConstants.homeTvShowsPaginationScrollThreshold,
      errorLayout: Axis.vertical,
    );
  }
}
