import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_metadata.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/formatters/string_helpers.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import 'media_details_surface_card.dart';

class MediaAttributionItem {
  const MediaAttributionItem({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
}

class MediaDetailsAttributionCard extends StatelessWidget {
  const MediaDetailsAttributionCard({super.key, required this.items});

  final List<MediaAttributionItem> items;

  static MediaAttributionItem? productionCompaniesItem(
    BuildContext context,
    List<ProductionCompany> companies,
  ) {
    final companyNames = joinNonEmpty(companies.map((c) => c.name));
    if (companyNames.isEmpty) return null;
    final locale = AppLocalizations.of(context)!;
    return MediaAttributionItem(
      icon: Icons.apartment_rounded,
      iconColor: context.colors.rhinoApprox,
      label: locale.productionLabel,
      value: companyNames,
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = items
        .where((item) => item.value.trim().isNotEmpty)
        .toList(growable: false);
    if (visibleItems.isEmpty) {
      return const SizedBox.shrink();
    }

    final colors = context.colors;
    final dimens = context.dimens;

    return MediaDetailsSurfaceCard(
      child: Column(
        children: [
          for (var i = 0; i < visibleItems.length; i++) ...[
            if (i > 0)
              Divider(
                height: dimens.dim1,
                thickness: dimens.dim1,
                color: colors.outlineVariant.withValues(
                  alpha: AppConstants.cardBorderOpacity,
                ),
              ),
            _AttributionRow(item: visibleItems[i]),
          ],
        ],
      ),
    );
  }
}

class _AttributionRow extends StatelessWidget {
  const _AttributionRow({required this.item});

  final MediaAttributionItem item;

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
          Icon(item.icon, size: dimens.dim18, color: item.iconColor),
          SizedBox(width: dimens.dim12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: typography.xSmallMedium.copyWith(
                    color: colors.rhinoApprox,
                  ),
                ),
                SizedBox(height: dimens.dim2),
                Text(
                  item.value.trim(),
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
