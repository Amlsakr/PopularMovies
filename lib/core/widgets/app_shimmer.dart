import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

class AppShimmer extends StatelessWidget {
  const AppShimmer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    final colors = context.colors;
    return child
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(
          duration: AppConstants.shimmerDuration,
          color: colors.outlineVariant.withValues(
            alpha: AppConstants.shimmerHighlightOpacity,
          ),
        );
  }
}

class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.radius,
    this.color,
  });

  final double? width;
  final double height;
  final double? radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? colors.surfaceContainer,
        borderRadius: BorderRadius.circular(radius ?? dimens.dim6),
      ),
    );
  }
}
