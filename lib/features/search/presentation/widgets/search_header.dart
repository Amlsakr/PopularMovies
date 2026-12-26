import 'package:popular_movies/core/utils/formatters/localized_metadata.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_assets.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/app_content_constraint.dart';
import 'package:popular_movies/core/widgets/app_pill_button.dart';
import 'package:popular_movies/core/widgets/app_search_field.dart';
import 'package:popular_movies/core/widgets/genre_filter_chip.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/search_media_type.dart';

class SearchHeader extends StatelessWidget {
  const SearchHeader({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.selectedMediaType,
    required this.selectedYear,
    required this.onBackTap,
    required this.onQueryChanged,
    required this.onQuerySubmitted,
    required this.onClearTap,
    required this.onMediaTypeSelected,
    required this.onYearTap,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final SearchMediaType selectedMediaType;
  final int? selectedYear;
  final VoidCallback onBackTap;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onQuerySubmitted;
  final VoidCallback onClearTap;
  final ValueChanged<SearchMediaType> onMediaTypeSelected;
  final VoidCallback onYearTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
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
            padding: EdgeInsets.fromLTRB(
              dimens.dim24,
              dimens.dim16,
              dimens.dim24,
              dimens.dim16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _PillSearchInputBar(
                  controller: controller,
                  focusNode: focusNode,
                  onBackTap: onBackTap,
                  onQueryChanged: onQueryChanged,
                  onQuerySubmitted: onQuerySubmitted,
                  onClearTap: onClearTap,
                ),
                SizedBox(height: dimens.dim12),
                Semantics(
                  container: true,
                  label: locale.searchFiltersLabel,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Padding(
                      padding: EdgeInsets.only(top: dimens.dim4),
                      child: Row(
                        children: [
                          GenreFilterChip(
                            key: const ValueKey<String>('search_chip_movies'),
                            label: locale.searchFilterMovies,
                            isSelected:
                                selectedMediaType == SearchMediaType.movie,
                            borderRadius: dimens.dim32,
                            padding: EdgeInsets.symmetric(
                              horizontal: dimens.dim16,
                              vertical: dimens.dim6,
                            ),
                            letterSpacing: 0.4,
                            usePressScale: true,
                            onTap: () =>
                                onMediaTypeSelected(SearchMediaType.movie),
                          ),
                          SizedBox(width: dimens.dim8),
                          GenreFilterChip(
                            key: const ValueKey<String>('search_chip_tv'),
                            label: locale.searchFilterTvShows,
                            isSelected: selectedMediaType == SearchMediaType.tv,
                            borderRadius: dimens.dim32,
                            padding: EdgeInsets.symmetric(
                              horizontal: dimens.dim16,
                              vertical: dimens.dim6,
                            ),
                            letterSpacing: 0.4,
                            usePressScale: true,
                            onTap: () =>
                                onMediaTypeSelected(SearchMediaType.tv),
                          ),
                          SizedBox(width: dimens.dim8),
                          _YearFilterTriggerChip(
                            key: const ValueKey<String>('search_year_trigger'),
                            selectedYear: selectedYear,
                            onTap: onYearTap,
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

class _PillSearchInputBar extends StatelessWidget {
  const _PillSearchInputBar({
    required this.controller,
    required this.focusNode,
    required this.onBackTap,
    required this.onQueryChanged,
    required this.onQuerySubmitted,
    required this.onClearTap,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onBackTap;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onQuerySubmitted;
  final VoidCallback onClearTap;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final locale = AppLocalizations.of(context)!;
    final colors = context.colors;
    return AppSearchField(
      controller: controller,
      focusNode: focusNode,
      hintText: locale.searchMoviesOrTvHint,
      onChanged: onQueryChanged,
      onSubmitted: onQuerySubmitted,
      onClear: onClearTap,
      clearSemanticLabel: locale.clearSearch,
      showFocusBorder: true,
      textStyle: context.typography.smallRegular.copyWith(
        color: colors.mirageApprox,
        fontWeight: FontWeight.w500,
      ),
      hintStyle: context.typography.smallRegular.copyWith(
        color: colors.rhinoApprox.withValues(
          alpha: AppConstants.searchHintTextOpacity,
        ),
      ),
      cursorColor: colors.governorBayApprox,
      padding: EdgeInsets.symmetric(
        horizontal: dimens.dim12,
        vertical: dimens.dim6,
      ),
      contentPadding: EdgeInsets.symmetric(vertical: dimens.dim6),
      leading: Semantics(
        button: true,
        label: locale.backToHome,
        child: IconButton(
          key: const ValueKey<String>('search_back_button'),
          onPressed: onBackTap,
          icon: const Icon(Icons.arrow_back_rounded),
          iconSize: dimens.dim20,
          color: colors.mirageApprox,
          padding: EdgeInsets.zero,
          constraints: BoxConstraints.tightFor(
            width: dimens.dim32,
            height: dimens.dim32,
          ),
        ),
      ),
      trailing: Padding(
        padding: EdgeInsetsDirectional.only(start: dimens.dim4),
        child: SvgPicture.asset(
          AppAssets.searchIcon,
          width: dimens.dim18,
          height: dimens.dim18,
          colorFilter: ColorFilter.mode(
            colors.governorBayApprox,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}

class _YearFilterTriggerChip extends StatelessWidget {
  const _YearFilterTriggerChip({
    super.key,
    required this.selectedYear,
    required this.onTap,
  });

  final int? selectedYear;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final hasYear = selectedYear != null;
    final locale = AppLocalizations.of(context)!;
    final label = selectedYear == null
        ? locale.anyYear
        : locale.integer(selectedYear!);

    return AppPillButton(
      label: label,
      isSelected: hasYear,
      onTap: onTap,
      padding: EdgeInsets.symmetric(
        horizontal: dimens.dim12,
        vertical: dimens.dim6,
      ),
      borderRadius: dimens.dim32,
      letterSpacing: 0.4,
      usePressScale: true,
      icon: Icons.calendar_today_outlined,
      iconSize: dimens.dim15,
      iconSpacing: dimens.dim6,
      trailingIcon: Icons.keyboard_arrow_down_rounded,
      trailingIconSize: dimens.dim16,
      selectedBackgroundColor: colorScheme.surface,
      selectedForegroundColor: colors.governorBayApprox,
      textStyle: typography.xSmallSemiBold.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
