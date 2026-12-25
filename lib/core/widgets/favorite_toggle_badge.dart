import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

class FavoriteToggleBadge extends StatelessWidget {
  const FavoriteToggleBadge({
    super.key,
    required this.isFavorite,
    required this.onTap,
    required this.size,
    required this.iconSize,
    this.inactiveColor,
    this.switchDuration = AppConstants.favoriteSwitchDuration,
    this.semanticLabel,
  });

  final bool isFavorite;
  final VoidCallback onTap;
  final double size;
  final double iconSize;
  final Color? inactiveColor;
  final Duration switchDuration;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final color = isFavorite
        ? colors.crimsonApprox
        : (inactiveColor ?? colors.scrimForeground);

    final badge = ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppConstants.glassBlurSigma,
          sigmaY: AppConstants.glassBlurSigma,
        ),
        child: Material(
          color: colors.badgeScrim,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: size,
              height: size,
              child: Center(
                child: AnimatedSwitcher(
                  duration: reduceMotion ? Duration.zero : switchDuration,
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey<bool>(isFavorite),
                    size: iconSize,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (semanticLabel == null) return badge;

    return Semantics(
      button: true,
      toggled: isFavorite,
      label: semanticLabel,
      child: badge,
    );
  }
}
