import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

class MovieDetailsOverviewSection extends StatelessWidget {
  const MovieDetailsOverviewSection({super.key, required this.overview});

  final String overview;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final hasOverview = overview.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
      child: Container(
        padding: EdgeInsets.all(dimens.dim16),
        decoration: BoxDecoration(
          color: colors.porcelainApprox,
          borderRadius: BorderRadius.circular(dimens.dim18),
          border: Border.all(
            color: colors.outlineVariant.withValues(
              alpha: AppConstants.cardBorderOpacity,
            ),
            width: dimens.dim1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: dimens.dim28,
                  height: dimens.dim28,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.auto_stories_outlined,
                    size: dimens.dim16,
                    color: colors.governorBayApprox,
                  ),
                ),
                SizedBox(width: dimens.dim8),
                Text(
                  AppString.overviewHeading,
                  style: typography.mediumSemiBold.copyWith(
                    color: colors.mirageApprox,
                  ),
                ),
              ],
            ),
            SizedBox(height: dimens.dim10),
            Text(
              hasOverview ? overview.trim() : AppString.noOverviewAvailable,
              style: typography.smallRegular.copyWith(
                color: hasOverview ? colors.rhinoApprox : colors.outline,
                height: 1.48,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
