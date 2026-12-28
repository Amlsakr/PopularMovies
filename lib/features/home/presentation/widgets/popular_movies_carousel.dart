import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/entrance.dart';
import 'package:popular_movies/core/widgets/horizontal_media_list.dart';
import 'package:popular_movies/core/widgets/media_card_placeholder.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/movie.dart';
import '../bloc/home_state.dart';
import 'popular_movie_card.dart';

class PopularMoviesCarousel extends StatelessWidget {
  const PopularMoviesCarousel({
    super.key,
    required this.movies,
    required this.status,
    this.favoriteIds = const {},
    required this.onMovieTap,
    required this.onFavoriteToggle,
    required this.baseDelay,
    required this.step,
    this.favoriteBadgeBuilder,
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
  final Widget Function(BuildContext context, Movie movie)?
  favoriteBadgeBuilder;
  final Duration baseDelay;
  final Duration step;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;

    return Entrance(
      delay: baseDelay,
      offset: Offset(
        Directionality.of(context) == TextDirection.rtl ? -0.18 : 0.18,
        0,
      ),
      child: SizedBox(height: dimens.dim200, child: _buildContent(context)),
    );
  }

  Widget _buildContent(BuildContext context) {
    final dimens = context.dimens;
    final locale = AppLocalizations.of(context)!;
    return HorizontalMediaList<Movie>(
      items: movies,
      isLoading:
          status == HomeLoadStatus.initial || status == HomeLoadStatus.loading,
      errorMessage: status == HomeLoadStatus.failure
          ? (errorMessage ?? locale.noMoviesFound)
          : null,
      emptyMessage: locale.noMoviesFound,
      placeholderCount: 4,
      placeholderBuilder: (_) => MediaCardPlaceholder(
        width: dimens.dim150,
        height: dimens.dim200,
        icon: Icons.movie_outlined,
      ),
      itemBuilder: (context, movie, index) => PopularMovieCard(
        key: ValueKey<int>(movie.id),
        movie: movie,
        useAccentShadow: index == 0,
        isFavorite: favoriteIds.contains(movie.id),
        onTap: () => onMovieTap(movie),
        onFavoriteTap: () => onFavoriteToggle(movie),
        favoriteBadgeBuilder: favoriteBadgeBuilder == null
            ? null
            : (context) => favoriteBadgeBuilder!(context, movie),
      ),
      onRetry: onRetry,
      isLoadingMore: isLoadingMore,
      hasMore: hasMore,
      onLoadMore: onLoadMore,
      scrollController: scrollController,
      paginationThreshold: AppConstants.homeMoviesPaginationScrollThreshold,
      errorLayout: Axis.vertical,
    );
  }
}
