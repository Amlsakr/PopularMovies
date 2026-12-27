import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_assets.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/app_content_constraint.dart';
import 'package:popular_movies/core/widgets/genre_filter_chip.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import '../../domain/entities/tv_show_category.dart';
import '../extensions/tv_show_category_label.dart';

class TvShowsHeader extends StatelessWidget {
  const TvShowsHeader({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.onBackTap,
    required this.onSearchTap,
  });

  final TvShowCategory selectedCategory;
  final ValueChanged<TvShowCategory> onCategorySelected;
  final VoidCallback onBackTap;
  final VoidCallback onSearchTap;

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
              dimens.dim16,
              dimens.dim24,
              dimens.dim16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _CircularHeaderButton(
                      buttonKey: const ValueKey<String>('tv_shows_back_button'),
                      semanticLabel: locale.backToHome,
                      onTap: onBackTap,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: dimens.dim20,
                        color: colors.mirageApprox,
                      ),
                    ),
                    SizedBox(width: dimens.dim12),
                    Expanded(
                      child: Text(
                        locale.tvShowsTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: typography.xxLargeBold.copyWith(
                          color: colors.mirageApprox,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    SizedBox(width: dimens.dim12),
                    _CircularHeaderButton(
                      buttonKey: const ValueKey<String>(
                        'tv_shows_search_button',
                      ),
                      semanticLabel: locale.searchTvShows,
                      onTap: onSearchTap,
                      child: SvgPicture.asset(
                        AppAssets.searchIcon,
                        width: dimens.dim20,
                        height: dimens.dim20,
                        colorFilter: ColorFilter.mode(
                          colors.mirageApprox,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: dimens.dim16),
                Semantics(
                  container: true,
                  label: locale.tvSeriesListsLabel,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < TvShowCategory.values.length; i++) ...[
                          if (i > 0) SizedBox(width: dimens.dim8),
                          GenreFilterChip(
                            key: ValueKey<String>(
                              'tv_shows_tab_${TvShowCategory.values[i].name}',
                            ),
                            label: TvShowCategory.values[i].localizedLabel(
                              locale,
                            ),
                            isSelected:
                                TvShowCategory.values[i] == selectedCategory,
                            borderRadius: dimens.dim32,
                            padding: EdgeInsets.symmetric(
                              horizontal: dimens.dim16,
                              vertical: dimens.dim8,
                            ),
                            letterSpacing: 0.4,
                            usePressScale: true,
                            onTap: () =>
                                onCategorySelected(TvShowCategory.values[i]),
                          ),
                        ],
                      ],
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

class _CircularHeaderButton extends StatelessWidget {
  const _CircularHeaderButton({
    required this.buttonKey,
    required this.semanticLabel,
    required this.onTap,
    required this.child,
  });

  final Key buttonKey;
  final String semanticLabel;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final colorScheme = Theme.of(context).colorScheme;

    return PressScale(
      scale: AppConstants.iconButtonPressScale,
      child: Semantics(
        button: true,
        label: semanticLabel,
        child: Tooltip(
          message: semanticLabel,
          excludeFromSemantics: true,
          child: Material(
            key: buttonKey,
            color: colorScheme.surface,
            shape: CircleBorder(
              side: BorderSide(
                color: colors.outlineVariant.withValues(
                  alpha: AppConstants.cardBorderOpacity,
                ),
                width: dimens.dim1,
              ),
            ),
            elevation: AppConstants.elevation2,
            shadowColor: colors.navBarShadow,
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: dimens.dim40,
                height: dimens.dim40,
                child: Center(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
