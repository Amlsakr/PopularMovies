import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/widgets/details/media_details_content_constraint.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';

import '../bloc/search_state.dart';

class SearchResultsHeader extends StatelessWidget {
  const SearchResultsHeader({
    super.key,
    required this.status,
    required this.totalResults,
    required this.hasActiveFilters,
    required this.onResetTap,
  });

  final SearchStatus status;
  final int totalResults;
  final bool hasActiveFilters;
  final VoidCallback onResetTap;

  String get _headingText {
    if (status == SearchStatus.initial || status == SearchStatus.loading) {
      return AppString.searchingLabel;
    }
    if (totalResults == 1) {
      return '1${AppString.resultSingularSuffix}';
    }
    return '${CompactNumberFormatter.format(totalResults)}${AppString.resultsPluralSuffix}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;

    return MediaDetailsContentConstraint(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          dimens.dim24,
          dimens.dim20,
          dimens.dim24,
          dimens.dim12,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                _headingText,
                key: const ValueKey<String>('search_results_heading'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typography.largeSemiBold.copyWith(
                  color: colors.mirageApprox,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            SizedBox(width: dimens.dim12),
            PressScale(
              child: Semantics(
                button: true,
                label: AppString.resetFilters,
                child: InkWell(
                  key: const ValueKey<String>('search_reset_button'),
                  onTap: onResetTap,
                  borderRadius: BorderRadius.circular(dimens.dim8),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: dimens.dim6,
                      vertical: dimens.dim4,
                    ),
                    child: Text(
                      AppString.resetFilters,
                      style: typography.xSmallSemiBold.copyWith(
                        color: hasActiveFilters
                            ? colors.governorBayApprox
                            : colors.governorBayApprox.withValues(
                                alpha: AppConstants.inactiveResetOpacity,
                              ),
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
