import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';

/// Shared section header with a circular icon badge, title, and optional
/// trailing metadata (which wraps onto a second line on narrow viewports).
class MediaDetailsSectionHeader extends StatelessWidget {
  const MediaDetailsSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;

    return Row(
      children: [
        Container(
          width: dimens.dim28,
          height: dimens.dim28,
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: dimens.dim16,
            color: colors.governorBayApprox,
          ),
        ),
        SizedBox(width: dimens.dim8),
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: dimens.dim8,
            runSpacing: dimens.dim2,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typography.mediumSemiBold.copyWith(
                  color: colors.mirageApprox,
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ],
    );
  }
}
