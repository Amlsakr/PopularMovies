import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/entrance.dart';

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
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;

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
                  AppString.popularTvShows,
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
                      AppString.seeAll,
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
    final dimens = context.dimens;
    final colors = context.colors;
    final typography = context.typography;

    if (status == HomeLoadStatus.initial || status == HomeLoadStatus.loading) {
      return ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
        itemCount: 5,
        separatorBuilder: (_, _) => SizedBox(width: dimens.dim16),
        itemBuilder: (_, _) => const _TvShowCardPlaceholder(),
      );
    }

    if (status == HomeLoadStatus.failure) {
      return Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              errorMessage ?? AppString.failedToLoadTvShows,
              style: typography.smallRegular.copyWith(color: colors.outline),
            ),
            if (onRetry != null) ...[
              SizedBox(width: dimens.dim8),
              TextButton(
                onPressed: onRetry,
                child: const Text(AppString.retry),
              ),
            ],
          ],
        ),
      );
    }

    if (shows.isEmpty) {
      return Center(
        child: Text(
          AppString.noTvShowsFound,
          style: typography.smallRegular.copyWith(color: colors.outline),
        ),
      );
    }

    final itemCount = shows.length + (isLoadingMore ? 1 : 0);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (hasMore &&
            !isLoadingMore &&
            onLoadMore != null &&
            notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 160) {
          onLoadMore!();
        }
        return false;
      },
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
        itemCount: itemCount,
        separatorBuilder: (_, _) => SizedBox(width: dimens.dim16),
        itemBuilder: (context, index) {
          if (index >= shows.length) {
            return const _TvShowCardPlaceholder();
          }

          final show = shows[index];
          return _TvShowCard(
            key: ValueKey<int>(show.id),
            show: show,
            useAccentShadow: index == 0,
            onTap: () => onShowTap(show),
          );
        },
      ),
    );
  }
}

class _TvShowCard extends StatefulWidget {
  const _TvShowCard({
    super.key,
    required this.show,
    required this.onTap,
    this.useAccentShadow = false,
  });

  final TvShow show;
  final VoidCallback onTap;
  final bool useAccentShadow;

  @override
  State<_TvShowCard> createState() => _TvShowCardState();
}

class _TvShowCardState extends State<_TvShowCard> {
  bool _pressed = false;

  String get _metadata {
    final year =
        widget.show.firstAirDate != null &&
            widget.show.firstAirDate!.length >= 4
        ? widget.show.firstAirDate!.substring(0, 4)
        : null;
    final rating = '\u2605 ${widget.show.voteAverage.toStringAsFixed(1)}';
    return year != null ? '$year \u00B7 $rating' : rating;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final posterUrl = widget.show.posterUrl;
    final shadowColor = widget.useAccentShadow
        ? colors.crimsonApprox.withValues(alpha: 0.35)
        : colors.cardShadow;

    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: GestureDetector(
          onTap: widget.onTap,
          child: SizedBox(
            width: dimens.dim80,
            child: Column(
              children: [
                Container(
                  width: dimens.dim80,
                  height: dimens.dim80,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(dimens.dim15),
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
                    borderRadius: BorderRadius.circular(dimens.dim15),
                    child: posterUrl == null || posterUrl.isEmpty
                        ? ColoredBox(
                            color: colors.surfaceContainer,
                            child: Icon(
                              Icons.live_tv_rounded,
                              size: dimens.dim24,
                              color: colors.outline,
                            ),
                          )
                        : CachedNetworkImage(
                            imageUrl: posterUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => ColoredBox(
                              color: colors.surfaceContainer,
                              child: Icon(
                                Icons.live_tv_rounded,
                                size: dimens.dim24,
                                color: colors.outline,
                              ),
                            ),
                            errorWidget: (context, url, error) => ColoredBox(
                              color: colors.surfaceContainer,
                              child: Icon(
                                Icons.live_tv_rounded,
                                size: dimens.dim24,
                                color: colors.outline,
                              ),
                            ),
                          ),
                  ),
                ),
                SizedBox(height: dimens.dim8),
                Text(
                  widget.show.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: typography.xSmallMedium.copyWith(
                    color: colors.mirageApprox,
                  ),
                ),
                SizedBox(height: dimens.dim2),
                Text(
                  _metadata,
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
      ),
    );
  }
}

class _TvShowCardPlaceholder extends StatelessWidget {
  const _TvShowCardPlaceholder();

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final colors = context.colors;

    final card = SizedBox(
      width: dimens.dim80,
      child: Column(
        children: [
          Container(
            width: dimens.dim80,
            height: dimens.dim80,
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: BorderRadius.circular(dimens.dim15),
            ),
            child: Icon(
              Icons.live_tv_rounded,
              size: dimens.dim24,
              color: colors.outline.withValues(alpha: 0.45),
            ),
          ),
          SizedBox(height: dimens.dim8),
          Container(
            width: dimens.dim64,
            height: dimens.dim10,
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: BorderRadius.circular(dimens.dim6),
            ),
          ),
          SizedBox(height: dimens.dim6),
          Container(
            width: dimens.dim45,
            height: dimens.dim8,
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: BorderRadius.circular(dimens.dim4),
            ),
          ),
        ],
      ),
    );

    if (MediaQuery.disableAnimationsOf(context)) return card;

    return card
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(
          duration: 1200.ms,
          color: colors.outlineVariant.withValues(alpha: 0.45),
        );
  }
}
