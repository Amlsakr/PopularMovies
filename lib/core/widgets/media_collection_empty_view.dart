import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/app_status_view.dart';

/// Shared empty state view for media collection tabs (Favorites & Watchlist).
class MediaCollectionEmptyView extends StatelessWidget {
  const MediaCollectionEmptyView({
    super.key,
    required this.mediaType,
    required this.movieIcon,
    required this.tvIcon,
    required this.movieTitle,
    required this.tvTitle,
    required this.movieMessage,
    required this.tvMessage,
    required this.movieActionLabel,
    required this.tvActionLabel,
    required this.iconColor,
    this.onExploreMovies,
    this.onExploreTvShows,
  });

  final MediaType mediaType;
  final IconData movieIcon;
  final IconData tvIcon;
  final String movieTitle;
  final String tvTitle;
  final String movieMessage;
  final String tvMessage;
  final String movieActionLabel;
  final String tvActionLabel;
  final Color iconColor;
  final VoidCallback? onExploreMovies;
  final VoidCallback? onExploreTvShows;

  @override
  Widget build(BuildContext context) {
    final isMovie = mediaType == MediaType.movie;
    final dimens = context.dimens;

    return AppStatusView(
      icon: isMovie ? movieIcon : tvIcon,
      iconColor: iconColor,
      title: isMovie ? movieTitle : tvTitle,
      message: isMovie ? movieMessage : tvMessage,
      messageHeight: AppConstants.statusMessageLineHeight,
      actionLabel: (isMovie ? onExploreMovies : onExploreTvShows) != null
          ? (isMovie ? movieActionLabel : tvActionLabel)
          : null,
      onAction: isMovie ? onExploreMovies : onExploreTvShows,
      actionHorizontalPadding: dimens.dim24,
      actionVerticalPadding: dimens.dim10,
      scrollable: true,
    );
  }
}
