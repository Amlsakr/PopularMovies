import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

import 'media_details_surface_card.dart';

class MediaStatItem {
  const MediaStatItem({
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final String label;
  final String value;
  final bool tabular;
}

class MediaDetailsStatsCard extends StatelessWidget {
  const MediaDetailsStatsCard({super.key, required this.items});

  final List<MediaStatItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final colors = context.colors;
    final dimens = context.dimens;

    return MediaDetailsSurfaceCard(
      padding: EdgeInsets.symmetric(
        vertical: dimens.dim16,
        horizontal: dimens.dim12,
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                VerticalDivider(
                  width: dimens.dim1,
                  thickness: dimens.dim1,
                  color: colors.outlineVariant.withValues(
                    alpha: AppConstants.cardBorderOpacity,
                  ),
                ),
              Expanded(child: _SpecColumn(item: items[i])),
            ],
          ],
        ),
      ),
    );
  }
}

class _SpecColumn extends StatelessWidget {
  const _SpecColumn({required this.item});

  final MediaStatItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dimens.dim8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              item.label,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: typography.xSmallMedium.copyWith(
                color: colors.rhinoApprox,
              ),
            ),
          ),
          SizedBox(height: dimens.dim4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              item.value,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: typography.smallSemiBold.copyWith(
                color: colors.mirageApprox,
                fontFeatures: item.tabular
                    ? const [FontFeature.tabularFigures()]
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
