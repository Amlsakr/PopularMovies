import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/app_content_constraint.dart';
import 'package:popular_movies/core/widgets/genre_filter_chip.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class FavoritesHeader extends StatelessWidget {
  const FavoritesHeader({
    super.key,
    required this.selectedMediaType,
    required this.onMediaTypeSelected,
  });

  final MediaType selectedMediaType;
  final ValueChanged<MediaType> onMediaTypeSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final locale = AppLocalizations.of(context)!;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.porcelainApprox,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(dimens.dim22),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: AppContentConstraint(
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              dimens.dim24,
              dimens.dim24,
              dimens.dim24,
              dimens.dim16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_rounded,
                      size: dimens.dim16,
                      color: colors.crimsonApprox,
                    ),
                    SizedBox(width: dimens.dim8),
                    Text(
                      locale.favoritesEyebrow,
                      style: typography.xSmallSemiBold.copyWith(
                        color: colors.rhinoApprox,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: dimens.dim12),
                Text(
                  locale.yourFavoritesTitle,
                  style: typography.xxLargeBold.copyWith(
                    color: colors.mirageApprox,
                    letterSpacing: 0.2,
                  ),
                ),
                SizedBox(height: dimens.dim12),
                Semantics(
                  container: true,
                  label: locale.favoritesMediaTypeLabel,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Padding(
                      padding: EdgeInsets.only(top: dimens.dim4),
                      child: Row(
                        children: [
                          GenreFilterChip(
                            key: const ValueKey<String>(
                              'favorites_chip_movies',
                            ),
                            label: locale.searchFilterMovies,
                            isSelected: selectedMediaType == MediaType.movie,
                            borderRadius: dimens.dim32,
                            padding: EdgeInsets.symmetric(
                              horizontal: dimens.dim16,
                              vertical: dimens.dim6,
                            ),
                            letterSpacing: 0.4,
                            usePressScale: true,
                            onTap: () => onMediaTypeSelected(MediaType.movie),
                          ),
                          SizedBox(width: dimens.dim8),
                          GenreFilterChip(
                            key: const ValueKey<String>('favorites_chip_tv'),
                            label: locale.searchFilterTvShows,
                            isSelected: selectedMediaType == MediaType.tv,
                            borderRadius: dimens.dim32,
                            padding: EdgeInsets.symmetric(
                              horizontal: dimens.dim16,
                              vertical: dimens.dim6,
                            ),
                            letterSpacing: 0.4,
                            usePressScale: true,
                            onTap: () => onMediaTypeSelected(MediaType.tv),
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
