import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';

import 'app_pill_button.dart';

class GenreFilterChip extends StatelessWidget {
  const GenreFilterChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
    this.borderRadius,
    this.padding,
    this.letterSpacing,
    this.usePressScale = false,
  }) : _isPill = false;

  const GenreFilterChip.pill({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
    this.padding,
    this.letterSpacing = 0.4,
    this.usePressScale = true,
  }) : _isPill = true,
       borderRadius = null;

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? letterSpacing;
  final bool usePressScale;
  final bool _isPill;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    return AppPillButton(
      label: label,
      isSelected: isSelected,
      onTap: onTap,
      borderRadius: _isPill ? dimens.dim32 : borderRadius,
      padding:
          padding ??
          (_isPill
              ? EdgeInsets.symmetric(
                  horizontal: dimens.dim16,
                  vertical: dimens.dim6,
                )
              : null),
      letterSpacing: letterSpacing != null
          ? context.letterSpacing(letterSpacing!)
          : null,
      usePressScale: usePressScale,
    );
  }
}
