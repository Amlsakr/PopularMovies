import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

import '../../domain/entities/movie_details.dart';

class MovieDetailsAttributionSection extends StatelessWidget {
  const MovieDetailsAttributionSection({super.key, required this.details});

  final MovieDetails details;

  @override
  Widget build(BuildContext context) {
    final collectionName = details.belongsToCollection?.name.trim();
    final hasCollection = collectionName != null && collectionName.isNotEmpty;
    final companyNames = details.productionCompanies
        .map((c) => c.name.trim())
        .where((name) => name.isNotEmpty)
        .toList(growable: false);
    final hasCompanies = companyNames.isNotEmpty;

    if (!hasCollection && !hasCompanies) {
      return const SizedBox.shrink();
    }

    final colors = context.colors;
    final dimens = context.dimens;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
      child: Container(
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
          children: [
            if (hasCollection)
              _AttributionRow(
                icon: Icons.collections_bookmark_outlined,
                iconColor: colors.governorBayApprox,
                label: AppString.collectionLabel,
                value: collectionName,
              ),
            if (hasCollection && hasCompanies)
              Divider(
                height: dimens.dim1,
                thickness: dimens.dim1,
                color: colors.outlineVariant.withValues(
                  alpha: AppConstants.cardBorderOpacity,
                ),
              ),
            if (hasCompanies)
              _AttributionRow(
                icon: Icons.apartment_rounded,
                iconColor: colors.rhinoApprox,
                label: AppString.productionLabel,
                value: companyNames.join(AppString.middleDotSeparator),
              ),
          ],
        ),
      ),
    );
  }
}

class _AttributionRow extends StatelessWidget {
  const _AttributionRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: dimens.dim16,
        vertical: dimens.dim12,
      ),
      child: Row(
        children: [
          Icon(icon, size: dimens.dim18, color: iconColor),
          SizedBox(width: dimens.dim12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: typography.xSmallMedium.copyWith(
                    color: colors.rhinoApprox,
                  ),
                ),
                SizedBox(height: dimens.dim2),
                Text(
                  value,
                  style: typography.xSmallSemiBold.copyWith(
                    color: colors.mirageApprox,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
