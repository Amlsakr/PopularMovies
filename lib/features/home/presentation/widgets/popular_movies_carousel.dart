import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/entrance.dart';

import '../../domain/entities/movie.dart';
import '../bloc/home_state.dart';
import 'popular_movie_card.dart';

class PopularMoviesCarousel extends StatelessWidget {
  const PopularMoviesCarousel({
    super.key,
    required this.movies,
    required this.status,
    required this.favoriteIds,
    required this.onMovieTap,
    required this.onFavoriteToggle,
    required this.baseDelay,
    required this.step,
    this.errorMessage,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.onLoadMore,
    this.onRetry,
    this.scrollController,
  });

  final List<Movie> movies;
  final HomeLoadStatus status;
  final String? errorMessage;
  final bool isLoadingMore;
  final bool hasMore;
  final VoidCallback? onLoadMore;
  final VoidCallback? onRetry;
  final ScrollController? scrollController;
  final Set<int> favoriteIds;
  final ValueChanged<Movie> onMovieTap;
  final ValueChanged<Movie> onFavoriteToggle;
  final Duration baseDelay;
  final Duration step;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;

    return Entrance(
      delay: baseDelay,
      offset: const Offset(0.18, 0),
      child: SizedBox(
        height: dimens.dim200,
        child: _buildContent(context),
      ),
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
        itemCount: 4,
        separatorBuilder: (_, _) => SizedBox(width: dimens.dim16),
        itemBuilder: (_, _) => const _MovieCardPlaceholder(),
      );
    }

    if (status == HomeLoadStatus.failure) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                errorMessage ?? AppString.noMoviesFound,
                textAlign: TextAlign.center,
                style: typography.smallRegular.copyWith(
                  color: colors.outline,
                ),
              ),
              if (onRetry != null) ...[
                SizedBox(height: dimens.dim12),
                TextButton(
                  onPressed: onRetry,
                  child: const Text(AppString.retry),
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (movies.isEmpty) {
      return Center(
        child: Text(
          AppString.noMoviesFound,
          style: typography.smallRegular.copyWith(color: colors.outline),
        ),
      );
    }

    final itemCount = movies.length + (isLoadingMore ? 1 : 0);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (hasMore &&
            !isLoadingMore &&
            onLoadMore != null &&
            notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 200) {
          onLoadMore!();
        }
        return false;
      },
      child: ListView.separated(
        controller: scrollController,
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
        itemCount: itemCount,
        separatorBuilder: (_, _) => SizedBox(width: dimens.dim16),
        itemBuilder: (context, index) {
          if (index >= movies.length) {
            return const _MovieCardPlaceholder();
          }

          final movie = movies[index];
          return PopularMovieCard(
            key: ValueKey<int>(movie.id),
            movie: movie,
            useAccentShadow: index == 0,
            isFavorite: favoriteIds.contains(movie.id),
            onTap: () => onMovieTap(movie),
            onFavoriteTap: () => onFavoriteToggle(movie),
          );
        },
      ),
    );
  }
}

class _MovieCardPlaceholder extends StatelessWidget {
  const _MovieCardPlaceholder();

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final colors = context.colors;

    final card = Container(
      width: dimens.dim150,
      height: dimens.dim200,
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(dimens.dim22),
      ),
      child: Center(
        child: Icon(
          Icons.movie_outlined,
          size: dimens.dim32,
          color: colors.outline.withValues(alpha: 0.45),
        ),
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
