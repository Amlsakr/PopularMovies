import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/widgets/media_collection_count_header.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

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

  String _headingText(AppLocalizations locale) {
    if (status == SearchStatus.initial || status == SearchStatus.loading) {
      return locale.searchingLabel;
    }
    return locale.resultsCount(
      totalResults,
      CompactNumberFormatter.format(totalResults, locale: locale),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final locale = AppLocalizations.of(context)!;

    return MediaCollectionCountHeader(
      isLoading: false,
      labelKey: const ValueKey<String>('search_results_heading'),
      label: _headingText(locale),
      letterSpacing: 0.2,
      padding: EdgeInsetsDirectional.fromSTEB(
        dimens.dim24,
        dimens.dim20,
        dimens.dim24,
        dimens.dim12,
      ),
      trailingWidget: Padding(
        padding: EdgeInsetsDirectional.only(start: dimens.dim12),
        child: PressScale(
          child: Semantics(
            button: true,
            label: locale.resetFilters,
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
                  locale.resetFilters,
                  style: typography.xSmallSemiBold.copyWith(
                    color: hasActiveFilters
                        ? colors.governorBayApprox
                        : colors.governorBayApprox.withValues(
                            alpha: AppConstants.inactiveResetOpacity,
                          ),
                    letterSpacing: context.letterSpacing(0.4),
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
