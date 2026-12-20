import 'package:flutter/material.dart';

import '../theme/theme_extensions.dart';

class GenreFilterChip extends StatelessWidget {
  const GenreFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(
            horizontal: dimens.dim16,
            vertical: dimens.dim8,
          ),
          decoration: BoxDecoration(
            color: isSelected ? colors.governorBayApprox : colorScheme.surface,
            borderRadius: BorderRadius.circular(dimens.dim8),
            border: Border.all(
              color: isSelected
                  ? colors.governorBayApprox
                  : colors.outlineVariant,
              width: dimens.dim1,
            ),
          ),
          child: Text(
            label,
            style: typography.xSmallSemiBold.copyWith(
              color: isSelected ? colorScheme.onSecondary : colors.rhinoApprox,
            ),
          ),
        ),
      ),
    );
  }
}
