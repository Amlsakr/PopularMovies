import 'package:flutter/material.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/glass_circle_button.dart';

/// Shared glass-circle toggle badge with animated icon scale transition.
class AnimatedGlassToggleBadge extends StatelessWidget {
  const AnimatedGlassToggleBadge({
    super.key,
    required this.isActive,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.color,
    required this.size,
    required this.iconSize,
    required this.onTap,
    this.switchDuration = AppConstants.favoriteSwitchDuration,
    this.showBorder = false,
    this.usePressScale = false,
    this.tooltip,
    this.semanticLabel,
  });

  final bool isActive;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final Color color;
  final double size;
  final double iconSize;
  final VoidCallback onTap;
  final Duration switchDuration;
  final bool showBorder;
  final bool usePressScale;
  final String? tooltip;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return GlassCircleButton(
      size: size,
      onTap: onTap,
      showBorder: showBorder,
      usePressScale: usePressScale,
      pressScale: AppConstants.iconButtonPressScale,
      tooltip: tooltip,
      semanticLabel: semanticLabel,
      toggled: isActive,
      child: AnimatedSwitcher(
        duration: reduceMotion ? Duration.zero : switchDuration,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isActive ? activeIcon : inactiveIcon,
          key: ValueKey<bool>(isActive),
          size: iconSize,
          color: color,
        ),
      ),
    );
  }
}
