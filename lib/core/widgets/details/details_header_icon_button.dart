import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/press_scale.dart';

class DetailsHeaderIconButton extends StatelessWidget {
  const DetailsHeaderIconButton({
    super.key,
    required this.tooltip,
    required this.onTap,
    required this.child,
    this.toggled,
  });

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;
  final bool? toggled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;

    return Semantics(
      button: true,
      toggled: toggled,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: PressScale(
          scale: AppConstants.iconButtonPressScale,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.glassOverlay,
                width: dimens.dim1,
              ),
            ),
            child: ClipOval(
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
                      width: dimens.dim40,
                      height: dimens.dim40,
                      child: Center(child: child),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
