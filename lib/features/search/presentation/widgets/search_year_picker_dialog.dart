import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';

sealed class SearchYearPickerSelection {
  const SearchYearPickerSelection();
}

final class SearchYearCleared extends SearchYearPickerSelection {
  const SearchYearCleared();
}

final class SearchYearPicked extends SearchYearPickerSelection {
  const SearchYearPicked(this.year);

  final int year;
}

Future<SearchYearPickerSelection?> showSearchYearPickerDialog(
  BuildContext context, {
  required int? selectedYear,
  int? currentYear,
}) {
  return showDialog<SearchYearPickerSelection>(
    context: context,
    builder: (dialogContext) => SearchYearPickerDialog(
      selectedYear: selectedYear,
      currentYear: currentYear ?? DateTime.now().year,
    ),
  );
}

class SearchYearPickerDialog extends StatelessWidget {
  const SearchYearPickerDialog({
    super.key,
    required this.selectedYear,
    required this.currentYear,
  });

  final int? selectedYear;
  final int currentYear;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;

    final minYear = AppConstants.searchMinReleaseYear;
    final maxYear = currentYear + AppConstants.searchMaxFutureYearOffset;

    return Dialog(
      backgroundColor: colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: dimens.dim24,
        vertical: dimens.dim32,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(dimens.dim22),
        side: BorderSide(color: colors.outlineVariant, width: dimens.dim1),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: dimens.dim298 + dimens.dim64,
          maxHeight: dimens.dim298 + dimens.dim126,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                dimens.dim20,
                dimens.dim16,
                dimens.dim12,
                dimens.dim8,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_month_rounded,
                          size: dimens.dim20,
                          color: colors.governorBayApprox,
                        ),
                        SizedBox(width: dimens.dim8),
                        Flexible(
                          child: Text(
                            AppString.selectReleaseYear,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: typography.mediumSemiBold.copyWith(
                              color: colors.mirageApprox,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const ValueKey<String>('year_picker_close_button'),
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: AppString.cancel,
                    icon: Icon(
                      Icons.close_rounded,
                      size: dimens.dim20,
                      color: colors.rhinoApprox,
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              height: dimens.dim1,
              thickness: dimens.dim1,
              color: colors.outlineVariant.withValues(
                alpha: AppConstants.cardBorderOpacity,
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => _CalendarYearGrid(
                  key: const ValueKey<String>('search_calendar_year_picker'),
                  minYear: minYear,
                  maxYear: maxYear,
                  currentYear: currentYear,
                  selectedYear: selectedYear,
                  viewportHeight: constraints.maxHeight,
                  onYearSelected: (year) =>
                      Navigator.of(context).pop(SearchYearPicked(year)),
                ),
              ),
            ),
            Divider(
              height: dimens.dim1,
              thickness: dimens.dim1,
              color: colors.outlineVariant.withValues(
                alpha: AppConstants.cardBorderOpacity,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: dimens.dim16,
                vertical: dimens.dim12,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PressScale(
                    child: Semantics(
                      button: true,
                      selected: selectedYear == null,
                      label: AppString.anyYear,
                      child: InkWell(
                        key: const ValueKey<String>('year_picker_any_year'),
                        onTap: () => Navigator.of(
                          context,
                        ).pop(const SearchYearCleared()),
                        borderRadius: BorderRadius.circular(dimens.dim32),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: dimens.dim14,
                            vertical: dimens.dim6,
                          ),
                          decoration: BoxDecoration(
                            color: selectedYear == null
                                ? colors.governorBayApprox
                                : colors.porcelainApprox,
                            borderRadius: BorderRadius.circular(dimens.dim32),
                            border: Border.all(
                              color: selectedYear == null
                                  ? colors.governorBayApprox
                                  : colors.outlineVariant,
                              width: dimens.dim1,
                            ),
                          ),
                          child: Text(
                            AppString.anyYear,
                            style: typography.xSmallSemiBold.copyWith(
                              color: selectedYear == null
                                  ? colorScheme.onSecondary
                                  : colors.rhinoApprox,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      AppString.cancel,
                      style: typography.xSmallSemiBold.copyWith(
                        color: colors.rhinoApprox,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarYearGrid extends StatefulWidget {
  const _CalendarYearGrid({
    super.key,
    required this.minYear,
    required this.maxYear,
    required this.currentYear,
    required this.selectedYear,
    required this.viewportHeight,
    required this.onYearSelected,
  });

  final int minYear;
  final int maxYear;
  final int currentYear;
  final int? selectedYear;
  final double viewportHeight;
  final ValueChanged<int> onYearSelected;

  @override
  State<_CalendarYearGrid> createState() => _CalendarYearGridState();
}

class _CalendarYearGridState extends State<_CalendarYearGrid> {
  static const int _columnCount = 3;

  ScrollController? _scrollController;
  bool _initializedOffset = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedOffset) {
      _initializedOffset = true;
      final dimens = context.dimens;
      final initialOffset = _computeInitialOffset(
        itemExtent: dimens.dim40,
        mainSpacing: dimens.dim8,
        verticalPadding: dimens.dim12,
      );
      _scrollController = ScrollController(initialScrollOffset: initialOffset);
    }
  }

  @override
  void dispose() {
    _scrollController?.dispose();
    super.dispose();
  }

  double _computeInitialOffset({
    required double itemExtent,
    required double mainSpacing,
    required double verticalPadding,
  }) {
    final totalCount = widget.maxYear - widget.minYear + 1;
    if (totalCount <= 0 || !widget.viewportHeight.isFinite) return 0;

    final totalRows = (totalCount / _columnCount).ceil();
    final contentHeight =
        (verticalPadding * 2) +
        (totalRows * itemExtent) +
        ((totalRows - 1) * mainSpacing);
    final maxScrollExtent = (contentHeight - widget.viewportHeight).clamp(
      0.0,
      double.infinity,
    );

    final focusYear = (widget.selectedYear ?? widget.currentYear).clamp(
      widget.minYear,
      widget.maxYear,
    );
    final focusRow = (focusYear - widget.minYear) ~/ _columnCount;
    final rowCenterY =
        verticalPadding +
        (focusRow * (itemExtent + mainSpacing)) +
        (itemExtent / 2);

    return (rowCenterY - (widget.viewportHeight / 2)).clamp(
      0.0,
      maxScrollExtent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final totalCount = widget.maxYear - widget.minYear + 1;

    return GridView.builder(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(
        horizontal: dimens.dim16,
        vertical: dimens.dim12,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _columnCount,
        mainAxisExtent: dimens.dim40,
        mainAxisSpacing: dimens.dim8,
        crossAxisSpacing: dimens.dim8,
      ),
      itemCount: totalCount,
      itemBuilder: (context, index) {
        final year = widget.minYear + index;
        final isSelected = widget.selectedYear == year;
        final isCurrentYear = widget.currentYear == year;

        final backgroundColor = isSelected
            ? colors.governorBayApprox
            : Colors.transparent;
        final foregroundColor = isSelected
            ? colorScheme.onSecondary
            : (isCurrentYear ? colors.governorBayApprox : colors.mirageApprox);
        final borderColor = isSelected || isCurrentYear
            ? colors.governorBayApprox
            : Colors.transparent;

        return Semantics(
          button: true,
          selected: isSelected,
          label: year.toString(),
          child: Material(
            color: backgroundColor,
            shape: StadiumBorder(
              side: BorderSide(color: borderColor, width: dimens.dim1),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: ValueKey<String>('calendar_year_$year'),
              onTap: () => widget.onYearSelected(year),
              child: Center(
                child: Text(
                  year.toString(),
                  style: typography.smallSemiBold.copyWith(
                    color: foregroundColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
