import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_assets.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/entrance.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import '../../../../core/widgets/genre_filter_chip.dart';
import '../../domain/entities/movie_category.dart';
import '../extensions/movie_category_label.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.genres,
    required this.selectedGenreId,
    required this.onGenreSelected,
    required this.onSearchToggle,
    required this.step,
  });

  final MovieCategory selectedCategory;
  final ValueChanged<MovieCategory> onCategorySelected;
  final List<Genre> genres;
  final int? selectedGenreId;
  final ValueChanged<int?> onGenreSelected;
  final VoidCallback onSearchToggle;
  final Duration step;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final locale = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(dimens.dim22),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            dimens.dim24,
            dimens.dim16,
            dimens.dim24,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Entrance(
                offset: const Offset(0, -0.3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          AppAssets.movieIcon,
                          width: dimens.dim16,
                          height: dimens.dim16,
                          colorFilter: ColorFilter.mode(
                            colors.ironApprox,
                            BlendMode.srcIn,
                          ),
                        ),

                        SizedBox(width: dimens.dim8),
                        Text(
                          locale.moviesLabel,
                          style: typography.smallHeavy.copyWith(
                            color: colors.ironApprox,
                            letterSpacing: context.letterSpacing(1.4),
                          ),
                        ),
                      ],
                    ),
                    _SearchToggleButton(onTap: onSearchToggle),
                  ],
                ),
              ),
              SizedBox(height: dimens.dim4),

              Entrance(
                delay: step,
                offset: const Offset(0, 0.2),
                child: Text.rich(
                  TextSpan(
                    style: typography.largeBoldProxima.copyWith(
                      color: colors.rhinoApprox,
                      letterSpacing: context.letterSpacing(0.2),
                      height: 1.45,
                    ),
                    children: [
                      TextSpan(text: '${locale.whatWouldYouLikeToSee} '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: _CategoryDropdown(
                          selectedCategory: selectedCategory,
                          onSelected: onCategorySelected,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: dimens.dim16),

              Entrance(
                delay: step * 2,
                offset: const Offset(0, 0.2),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    children: [
                      GenreFilterChip(
                        label: locale.genreAll,
                        isSelected: selectedGenreId == null,
                        onTap: () => onGenreSelected(null),
                      ),
                      for (final genre in genres) ...[
                        SizedBox(width: dimens.dim8),
                        GenreFilterChip(
                          label: genre.name,
                          isSelected: genre.id == selectedGenreId,
                          onTap: () => onGenreSelected(genre.id),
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
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  const _CategoryDropdown({
    required this.selectedCategory,
    required this.onSelected,
  });

  final MovieCategory selectedCategory;
  final ValueChanged<MovieCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final locale = AppLocalizations.of(context)!;
    return PopupMenuButton<MovieCategory>(
      initialValue: selectedCategory,
      onSelected: onSelected,
      tooltip: locale.selectCategory,
      offset: Offset(0, dimens.dim34),
      color: colorScheme.surface,
      elevation: AppConstants.elevation8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(dimens.dim18),
        side: BorderSide(color: colors.outlineVariant, width: dimens.dim1),
      ),
      itemBuilder: (context) => [
        for (final category in MovieCategory.values)
          PopupMenuItem<MovieCategory>(
            value: category,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  category.localizedLabel(locale),
                  style: typography.smallSemiBold.copyWith(
                    color: category == selectedCategory
                        ? colors.governorBayApprox
                        : colors.mirageApprox,
                  ),
                ),
                if (category == selectedCategory)
                  Icon(
                    Icons.check_rounded,
                    size: dimens.dim16,
                    color: colors.governorBayApprox,
                  ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: EdgeInsets.only(bottom: dimens.dim2),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: colors.governorBayApprox,
              width: dimens.dim2,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              selectedCategory.localizedLabel(locale),
              style: typography.largeBoldProxima.copyWith(
                color: colors.governorBayApprox,
                letterSpacing: context.letterSpacing(0.2),
                height: 1.25,
              ),
            ),
            SizedBox(width: dimens.dim4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: dimens.dim20,
              color: colors.governorBayApprox,
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchToggleButton extends StatelessWidget {
  const _SearchToggleButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final locale = AppLocalizations.of(context)!;

    return PressScale(
      scale: AppConstants.iconButtonPressScale,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Semantics(
          button: true,
          label: locale.searchMovies,
          child: SizedBox(
            width: dimens.dim40,
            height: dimens.dim40,
            child: Center(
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
          ),
        ),
      ),
    );
  }
}
