import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/entrance.dart';

import '../../../../core/widgets/genre_filter_chip.dart';
import '../../domain/entities/genre.dart';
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
    required this.isSearchOpen,
    required this.onSearchToggle,
    required this.searchController,
    required this.onSearchChanged,
    required this.step,
  });

  final MovieCategory selectedCategory;
  final ValueChanged<MovieCategory> onCategorySelected;
  final List<Genre> genres;
  final int? selectedGenreId;
  final ValueChanged<int?> onGenreSelected;
  final bool isSearchOpen;
  final VoidCallback onSearchToggle;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final Duration step;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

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
          padding: EdgeInsets.fromLTRB(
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
                          'assets/icons/movie.svg',
                          width: dimens.dim16,
                          height: dimens.dim16,
                          colorFilter: ColorFilter.mode(
                            colors.ironApprox,
                            BlendMode.srcIn,
                          ),
                        ),

                        SizedBox(width: dimens.dim8),
                        Text(
                          AppString.moviesLabel,
                          style: typography.smallHeavy.copyWith(
                            color: colors.ironApprox,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ],
                    ),
                    _SearchToggleButton(
                      isOpen: isSearchOpen,
                      onTap: onSearchToggle,
                    ),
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
                      letterSpacing: 0.2,
                      height: 1.45,
                    ),
                    children: [
                      const TextSpan(
                        text: '${AppString.whatWouldYouLikeToSee} ',
                      ),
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

              AnimatedSize(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: isSearchOpen
                    ? Padding(
                        padding: EdgeInsets.only(top: dimens.dim12),
                        child: _SearchInputBar(
                          controller: searchController,
                          onChanged: onSearchChanged,
                        ),
                      )
                    : const SizedBox.shrink(),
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
                        label: AppString.genreAll,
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

    return PopupMenuButton<MovieCategory>(
      initialValue: selectedCategory,
      onSelected: onSelected,
      tooltip: AppString.selectCategory,
      offset: Offset(0, dimens.dim34),
      color: colorScheme.surface,
      elevation: 8,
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
                  category.label,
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
              selectedCategory.label,
              style: typography.largeBoldProxima.copyWith(
                color: colors.governorBayApprox,
                letterSpacing: 0.2,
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

class _SearchToggleButton extends StatefulWidget {
  const _SearchToggleButton({required this.isOpen, required this.onTap});

  final bool isOpen;
  final VoidCallback onTap;

  @override
  State<_SearchToggleButton> createState() => _SearchToggleButtonState();
}

class _SearchToggleButtonState extends State<_SearchToggleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;

    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: InkWell(
          onTap: widget.onTap,
          child: Semantics(
            button: true,
            label: AppString.searchMovies,
            child: SizedBox(
              width: dimens.dim40,
              height: dimens.dim40,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: widget.isOpen
                    ? Icon(
                        Icons.close_rounded,
                        key: const ValueKey<bool>(true),
                        size: dimens.dim20,
                        color: colors.mirageApprox,
                      )
                    : SvgPicture.asset(
                        'assets/icons/search.svg',
                        key: const ValueKey<bool>(false),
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
      ),
    );
  }
}

class _SearchInputBar extends StatelessWidget {
  const _SearchInputBar({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(dimens.dim32),
        border: Border.all(color: colors.outlineVariant, width: dimens.dim1),
        boxShadow: [
          BoxShadow(
            color: colors.navBarShadow,
            blurRadius: dimens.dim8,
            offset: Offset(0, dimens.dim2),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: dimens.dim16),
      child: Row(
        children: [
          SvgPicture.asset(
            'assets/icons/search.svg',
            width: dimens.dim18,
            height: dimens.dim18,
            colorFilter: ColorFilter.mode(colors.rhinoApprox, BlendMode.srcIn),
          ),
          SizedBox(width: dimens.dim8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              autofocus: true,
              style: typography.smallRegular.copyWith(
                color: colors.mirageApprox,
              ),
              decoration: InputDecoration(
                hintText: AppString.searchMoviesOrTvHint,
                hintStyle: typography.smallRegular.copyWith(
                  color: colors.outline,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: dimens.dim10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
