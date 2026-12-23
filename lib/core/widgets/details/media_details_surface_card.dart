import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

class MediaDetailsSurfaceCard extends StatelessWidget {
  const MediaDetailsSurfaceCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dimens.dim24),
      child: Container(
        padding: padding,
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
        child: child,
      ),
    );
  }
}

/// Nested surface card used inside a [MediaDetailsSurfaceCard] (for example,
/// season tiles and episode summary cards).
class MediaDetailsInnerCard extends StatelessWidget {
  const MediaDetailsInnerCard({
    super.key,
    required this.child,
    this.padding,
    this.width,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: width,
      padding: padding ?? EdgeInsets.all(dimens.dim12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(dimens.dim15),
        border: Border.all(
          color: colors.outlineVariant.withValues(
            alpha: AppConstants.cardBorderOpacity,
          ),
          width: dimens.dim1,
        ),
      ),
      child: child,
    );
  }
}
