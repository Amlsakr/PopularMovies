import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/app_status_view.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class FavoritesEmptyView extends StatelessWidget {
  const FavoritesEmptyView({
    super.key,
    required this.mediaType,
    this.onExploreTap,
  });

  final MediaType mediaType;
  final VoidCallback? onExploreTap;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final colors = context.colors;
    final locale = AppLocalizations.of(context)!;

    final (title, subtitle, ctaLabel) = switch (mediaType) {
      MediaType.movie => (
        locale.noFavoriteMoviesTitle,
        locale.noFavoriteMoviesSubtitle,
        locale.exploreMovies,
      ),
      MediaType.tv => (
        locale.noFavoriteTvShowsTitle,
        locale.noFavoriteTvShowsSubtitle,
        locale.exploreTvShows,
      ),
    };

    return AppStatusView(
      icon: Icons.favorite_border_rounded,
      iconColor: colors.crimsonApprox,
      title: title,
      message: subtitle,
      messageHeight: 1.4,
      actionLabel: onExploreTap != null ? ctaLabel : null,
      onAction: onExploreTap,
      actionHorizontalPadding: dimens.dim24,
      actionVerticalPadding: dimens.dim10,
      scrollable: true,
    );
  }
}
