import 'package:flutter/material.dart';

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
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? letterSpacing;
  final bool usePressScale;

  @override
  Widget build(BuildContext context) {
    return AppPillButton(
      label: label,
      isSelected: isSelected,
      onTap: onTap,
      borderRadius: borderRadius,
      padding: padding,
      letterSpacing: letterSpacing,
      usePressScale: usePressScale,
    );
  }
}
