import 'package:flutter/material.dart';

import '../theme/theme_extensions.dart';
import '../utils/constants/app_constants.dart';
import 'press_scale.dart';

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
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final chip = AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : AppConstants.stateTransitionDuration,
      curve: Curves.easeOut,
      padding:
          padding ??
          EdgeInsets.symmetric(
            horizontal: dimens.dim16,
            vertical: dimens.dim8,
          ),
      decoration: BoxDecoration(
        color: isSelected ? colors.governorBayApprox : colorScheme.surface,
        borderRadius: BorderRadius.circular(borderRadius ?? dimens.dim8),
        border: Border.all(
          color: isSelected ? colors.governorBayApprox : colors.outlineVariant,
          width: dimens.dim1,
        ),
      ),
      child: Text(
        label,
        style: typography.xSmallSemiBold.copyWith(
          color: isSelected ? colorScheme.onSecondary : colors.rhinoApprox,
          letterSpacing: letterSpacing,
        ),
      ),
    );

    if (onTap == null) {
      return Semantics(label: label, child: chip);
    }

    final interactive = Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: GestureDetector(onTap: onTap, child: chip),
    );

    return usePressScale ? PressScale(child: interactive) : interactive;
  }
}
