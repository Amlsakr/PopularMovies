import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/details/media_details_content_constraint.dart';
import 'package:popular_movies/core/widgets/genre_filter_chip.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';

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

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.porcelainApprox,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(dimens.dim22),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: MediaDetailsContentConstraint(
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
                  label: AppString.searchFiltersLabel,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Padding(
                      padding: EdgeInsets.only(top: dimens.dim4),
                      child: Row(
                        children: [
                          GenreFilterChip(
                            key: const ValueKey<String>('search_chip_movies'),
                            label: AppString.searchFilterMovies,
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
                            label: AppString.searchFilterTvShows,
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

class _PillSearchInputBar extends StatefulWidget {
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
  State<_PillSearchInputBar> createState() => _PillSearchInputBarState();
}

class _PillSearchInputBarState extends State<_PillSearchInputBar> {
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _isFocused = widget.focusNode.hasFocus;
    widget.focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant _PillSearchInputBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_handleFocusChange);
      _isFocused = widget.focusNode.hasFocus;
      widget.focusNode.addListener(_handleFocusChange);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_handleFocusChange);
    super.dispose();
  }

  void _handleFocusChange() {
    if (!mounted) return;
    final nextFocused = widget.focusNode.hasFocus;
    if (_isFocused != nextFocused) {
      setState(() => _isFocused = nextFocused);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : AppConstants.stateTransitionDuration,
      curve: Curves.easeOut,
      padding: EdgeInsets.symmetric(
        horizontal: dimens.dim12,
        vertical: dimens.dim6,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(dimens.dim32),
        border: Border.all(
          color: _isFocused
              ? colors.governorBayApprox
              : colors.outlineVariant.withValues(
                  alpha: AppConstants.searchBarBorderOpacity,
                ),
          width: dimens.dim1,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.navBarShadow,
            blurRadius: dimens.dim8,
            offset: Offset(0, dimens.dim2),
          ),
        ],
      ),
      child: Row(
        children: [
          PressScale(
            scale: AppConstants.iconButtonPressScale,
            child: Semantics(
              button: true,
              label: AppString.backToHome,
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const ValueKey<String>('search_back_button'),
                  onTap: widget.onBackTap,
                  child: SizedBox(
                    width: dimens.dim32,
                    height: dimens.dim32,
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: dimens.dim20,
                      color: colors.mirageApprox,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: dimens.dim8),
          Expanded(
            child: TextField(
              key: const ValueKey<String>('search_text_field'),
              controller: widget.controller,
              focusNode: widget.focusNode,
              onChanged: widget.onQueryChanged,
              onSubmitted: widget.onQuerySubmitted,
              textInputAction: TextInputAction.search,
              style: typography.smallRegular.copyWith(
                color: colors.mirageApprox,
                fontWeight: FontWeight.w500,
              ),
              cursorColor: colors.governorBayApprox,
              decoration: InputDecoration(
                hintText: AppString.searchMoviesOrTvHint,
                hintStyle: typography.smallRegular.copyWith(
                  color: colors.rhinoApprox.withValues(
                    alpha: AppConstants.searchHintTextOpacity,
                  ),
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: dimens.dim6),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: EdgeInsets.only(left: dimens.dim4),
                child: PressScale(
                  scale: AppConstants.iconButtonPressScale,
                  child: Semantics(
                    button: true,
                    label: AppString.clearSearch,
                    child: Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: const ValueKey<String>('search_clear_button'),
                        onTap: widget.onClearTap,
                        child: SizedBox(
                          width: dimens.dim28,
                          height: dimens.dim28,
                          child: Icon(
                            Icons.close_rounded,
                            size: dimens.dim18,
                            color: colors.rhinoApprox,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          SizedBox(width: dimens.dim4),
          SizedBox(
            width: dimens.dim32,
            height: dimens.dim32,
            child: Center(
              child: SvgPicture.asset(
                'assets/icons/search.svg',
                width: dimens.dim18,
                height: dimens.dim18,
                colorFilter: ColorFilter.mode(
                  colors.governorBayApprox,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ],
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
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final hasYear = selectedYear != null;
    final label = selectedYear?.toString() ?? AppString.anyYear;
    final foregroundColor = hasYear
        ? colors.governorBayApprox
        : colors.rhinoApprox;

    return PressScale(
      child: Semantics(
        button: true,
        selected: hasYear,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: reduceMotion
                ? Duration.zero
                : AppConstants.stateTransitionDuration,
            curve: Curves.easeOut,
            padding: EdgeInsets.symmetric(
              horizontal: dimens.dim12,
              vertical: dimens.dim6,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(dimens.dim32),
              border: Border.all(
                color: hasYear
                    ? colors.governorBayApprox
                    : colors.outlineVariant,
                width: dimens.dim1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: dimens.dim15,
                  color: foregroundColor,
                ),
                SizedBox(width: dimens.dim6),
                Text(
                  label,
                  style: typography.xSmallSemiBold.copyWith(
                    color: foregroundColor,
                    letterSpacing: 0.4,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                SizedBox(width: dimens.dim4),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: dimens.dim16,
                  color: foregroundColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
