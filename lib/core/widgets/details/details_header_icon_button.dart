import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/glass_circle_button.dart';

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
    return GlassCircleButton(
      size: context.dimens.dim40,
      onTap: onTap,
      showBorder: true,
      usePressScale: true,
      pressScale: AppConstants.iconButtonPressScale,
      tooltip: tooltip,
      toggled: toggled,
      child: child,
    );
  }
}
