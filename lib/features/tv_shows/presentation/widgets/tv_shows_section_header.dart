import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/widgets/app_content_constraint.dart';
import 'package:popular_movies/core/widgets/app_shimmer.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import '../../domain/entities/tv_show_category.dart';
import '../bloc/tv_shows_state.dart';
import '../extensions/tv_show_category_label.dart';

class TvShowsSectionHeader extends StatelessWidget {
  const TvShowsSectionHeader({
    super.key,
    required this.selectedCategory,
    required this.status,
    required this.totalResults,
    this.loadedCount = 0,
  });

  final TvShowCategory selectedCategory;
  final TvShowsStatus status;
  final int totalResults;
  final int loadedCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final locale = AppLocalizations.of(context)!;
    final isLoading =
        status == TvShowsStatus.initial || status == TvShowsStatus.loading;
    final effectiveCount = totalResults > 0 ? totalResults : loadedCount;

    return AppContentConstraint(
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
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
                selectedCategory.localizedLabel(locale),
                key: const ValueKey<String>('tv_shows_list_heading'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typography.largeSemiBold.copyWith(
                  color: colors.mirageApprox,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            if (isLoading) ...[
              SizedBox(width: dimens.dim12),
              AppShimmer(
                child: ShimmerBox(
                  width: dimens.dim55,
                  height: dimens.dim14,
                  radius: dimens.dim6,
                ),
              ),
            ] else if (status == TvShowsStatus.success) ...[
              SizedBox(width: dimens.dim12),
              Text(
                locale.seriesCount(
                  effectiveCount,
                  CompactNumberFormatter.format(effectiveCount, locale: locale),
                ),
                key: const ValueKey<String>('tv_shows_series_count'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typography.xSmallMedium.copyWith(
                  color: colors.rhinoApprox,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
