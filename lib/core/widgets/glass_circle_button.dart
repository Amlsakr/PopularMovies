import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';

/// Circular glassmorphic blurred icon button shared across cards and headers.
class GlassCircleButton extends StatelessWidget {
  const GlassCircleButton({
    super.key,
    required this.size,
    required this.onTap,
    required this.child,
    this.showBorder = false,
    this.usePressScale = false,
    this.pressScale = AppConstants.iconButtonPressScale,
    this.tooltip,
    this.semanticLabel,
    this.toggled,
  });

  final double size;
  final VoidCallback onTap;
  final Widget child;
  final bool showBorder;
  final bool usePressScale;
  final double pressScale;
  final String? tooltip;
  final String? semanticLabel;
  final bool? toggled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;

    Widget button = ClipOval(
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
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );

    if (showBorder) {
      button = DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: colors.glassOverlay, width: dimens.dim1),
        ),
        child: button,
      );
    }

    if (usePressScale) {
      button = PressScale(scale: pressScale, child: button);
    }

    if (tooltip != null) {
      button = Tooltip(
        message: tooltip!,
        excludeFromSemantics: true,
        child: button,
      );
    }

    final effectiveLabel = semanticLabel ?? tooltip;
    if (effectiveLabel != null) {
      button = Semantics(
        button: true,
        toggled: toggled,
        label: effectiveLabel,
        child: button,
      );
    }

    return button;
  }
}
