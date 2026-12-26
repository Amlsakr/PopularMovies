import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

/// Shared surface card with standard rounded border and subtle outline.
class AppSurfaceCard extends StatelessWidget {
  const AppSurfaceCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;

    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.porcelainApprox,
        borderRadius: BorderRadius.circular(borderRadius ?? dimens.dim18),
        border: Border.all(
          color: colors.outlineVariant.withValues(
            alpha: AppConstants.cardBorderOpacity,
          ),
          width: dimens.dim1,
        ),
      ),
      child: child,
    );

    if (margin == null) return card;
    return Padding(padding: margin!, child: card);
  }
}

/// Nested surface card used inside an [AppSurfaceCard] (for example,
/// season tiles and episode summary cards).
class AppInnerCard extends StatelessWidget {
  const AppInnerCard({
    super.key,
    required this.child,
    this.padding,
    this.width,
    this.borderRadius,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? borderRadius;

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
        borderRadius: BorderRadius.circular(borderRadius ?? dimens.dim15),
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
