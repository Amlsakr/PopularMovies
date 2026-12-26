import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/app_shimmer.dart';

class MediaCardPlaceholder extends StatelessWidget {
  const MediaCardPlaceholder({
    super.key,
    required this.width,
    required this.height,
    required this.icon,
    this.iconSize,
    this.borderRadius,
    this.enableShimmer = true,
  });

  final double width;
  final double height;
  final IconData icon;
  final double? iconSize;
  final double? borderRadius;
  final bool enableShimmer;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final colors = context.colors;
    final card = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(borderRadius ?? dimens.dim22),
      ),
      child: Center(
        child: Icon(
          icon,
          size: iconSize ?? dimens.dim32,
          color: colors.outline.withValues(
            alpha: AppConstants.shimmerHighlightOpacity,
          ),
        ),
      ),
    );
    return enableShimmer ? AppShimmer(child: card) : card;
  }
}
