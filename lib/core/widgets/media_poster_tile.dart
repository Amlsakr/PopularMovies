import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/media_poster_image.dart';

/// Shared rounded poster surface used by cards and result rows.
class MediaPosterTile extends StatelessWidget {
  const MediaPosterTile({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
    this.fallbackBuilder,
    this.placeholderBuilder,
    this.fallbackIcon,
    this.borderRadius,
    this.boxShadow,
    this.backgroundColor,
    this.overlay,
  }) : assert(
         fallbackBuilder != null || fallbackIcon != null,
         'Either fallbackBuilder or fallbackIcon must be provided.',
       ),
       assert(
         placeholderBuilder != null || fallbackIcon != null,
         'Either placeholderBuilder or fallbackIcon must be provided.',
       );

  /// Standard drop shadow shared by Home poster cards.
  static List<BoxShadow> cardShadow(
    BuildContext context, {
    bool useAccentShadow = false,
  }) {
    final colors = context.colors;
    final dimens = context.dimens;
    final shadowColor = useAccentShadow
        ? colors.crimsonApprox.withValues(
            alpha: AppConstants.accentShadowOpacity,
          )
        : colors.cardShadow;
    return [
      BoxShadow(
        color: shadowColor,
        blurRadius: dimens.dim26,
        spreadRadius: -dimens.dim8,
        offset: Offset(0, dimens.dim16),
      ),
    ];
  }

  final String? imageUrl;
  final double width;
  final double height;
  final WidgetBuilder? fallbackBuilder;
  final WidgetBuilder? placeholderBuilder;
  final IconData? fallbackIcon;
  final double? borderRadius;
  final List<BoxShadow>? boxShadow;
  final Color? backgroundColor;
  final List<Widget>? overlay;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final radius = borderRadius ?? dimens.dim15;

    final effectivePlaceholderBuilder =
        placeholderBuilder ??
        (_) => ColoredBox(
          color: colors.surfaceContainer,
          child: Center(
            child: Icon(
              fallbackIcon!,
              size: dimens.dim28,
              color: colors.outline,
            ),
          ),
        );
    final effectiveFallbackBuilder =
        fallbackBuilder ??
        (_) => MediaGradientFallback(
          child: Center(
            child: Icon(
              fallbackIcon!,
              size: dimens.dim28,
              color: colors.scrimForeground.withValues(
                alpha: AppConstants.posterFallbackIconOpacity,
              ),
            ),
          ),
        );

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surfaceContainer,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: boxShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            MediaPosterImage(
              imageUrl: imageUrl,
              fallbackBuilder: effectiveFallbackBuilder,
              placeholderBuilder: effectivePlaceholderBuilder,
            ),
            ...?overlay,
          ],
        ),
      ),
    );
  }
}
