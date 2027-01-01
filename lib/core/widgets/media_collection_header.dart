import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/app_header_shell.dart';
import 'package:popular_movies/core/widgets/genre_filter_chip.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

/// Shared top rounded header for media collection screens (Favorites & Watchlist).
class MediaCollectionHeader extends StatelessWidget {
  const MediaCollectionHeader({
    super.key,
    required this.eyebrowIcon,
    required this.eyebrowIconColor,
    required this.eyebrowLabel,
    required this.title,
    required this.mediaTypeSemanticLabel,
    required this.selectedMediaType,
    required this.onMediaTypeSelected,
    this.moviesChipKey,
    this.tvChipKey,
    this.showBackButton = false,
    this.backButtonTooltip,
  });

  final IconData eyebrowIcon;
  final Color eyebrowIconColor;
  final String eyebrowLabel;
  final String title;
  final String mediaTypeSemanticLabel;
  final MediaType selectedMediaType;
  final ValueChanged<MediaType> onMediaTypeSelected;
  final Key? moviesChipKey;
  final Key? tvChipKey;
  final bool showBackButton;
  final String? backButtonTooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final locale = AppLocalizations.of(context)!;

    return AppHeaderShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showBackButton) ...[
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    size: dimens.dim20,
                    color: colors.mirageApprox,
                  ),
                  tooltip: backButtonTooltip ?? locale.backToHome,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  visualDensity: VisualDensity.compact,
                ),
                SizedBox(width: dimens.dim8),
              ],
              Icon(eyebrowIcon, size: dimens.dim16, color: eyebrowIconColor),
              SizedBox(width: dimens.dim8),
              Text(
                eyebrowLabel,
                style: typography.xSmallSemiBold.copyWith(
                  color: colors.rhinoApprox,
                  letterSpacing: context.letterSpacing(1.4),
                ),
              ),
            ],
          ),
          SizedBox(height: dimens.dim12),
          Text(
            title,
            style: typography.xxLargeBold.copyWith(
              color: colors.mirageApprox,
              letterSpacing: context.letterSpacing(0.2),
            ),
          ),
          SizedBox(height: dimens.dim12),
          Semantics(
            container: true,
            label: mediaTypeSemanticLabel,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Padding(
                padding: EdgeInsets.only(top: dimens.dim4),
                child: Row(
                  children: [
                    GenreFilterChip.pill(
                      key: moviesChipKey,
                      label: locale.searchFilterMovies,
                      isSelected: selectedMediaType == MediaType.movie,
                      onTap: () => onMediaTypeSelected(MediaType.movie),
                    ),
                    SizedBox(width: dimens.dim8),
                    GenreFilterChip.pill(
                      key: tvChipKey,
                      label: locale.searchFilterTvShows,
                      isSelected: selectedMediaType == MediaType.tv,
                      onTap: () => onMediaTypeSelected(MediaType.tv),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
