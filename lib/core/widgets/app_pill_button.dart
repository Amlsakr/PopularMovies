import 'package:flutter/material.dart';

import '../theme/theme_extensions.dart';
import '../utils/constants/app_constants.dart';
import 'press_scale.dart';

class AppPillButton extends StatelessWidget {
  const AppPillButton({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
    this.padding,
    this.borderRadius,
    this.letterSpacing,
    this.usePressScale = false,
    this.icon,
    this.iconSize,
    this.iconSpacing,
    this.trailingIcon,
    this.trailingIconSize,
    this.selectedBackgroundColor,
    this.selectedForegroundColor,
    this.unselectedBackgroundColor,
    this.unselectedForegroundColor,
    this.textStyle,
    this.centerContent = false,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;
  final double? letterSpacing;
  final bool usePressScale;
  final IconData? icon;
  final double? iconSize;
  final double? iconSpacing;
  final IconData? trailingIcon;
  final double? trailingIconSize;
  final Color? selectedBackgroundColor;
  final Color? selectedForegroundColor;
  final Color? unselectedBackgroundColor;
  final Color? unselectedForegroundColor;
  final TextStyle? textStyle;
  final bool centerContent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final foregroundColor = isSelected
        ? (selectedForegroundColor ?? colorScheme.onSecondary)
        : (unselectedForegroundColor ?? colors.rhinoApprox);
    final backgroundColor = isSelected
        ? (selectedBackgroundColor ?? colors.governorBayApprox)
        : (unselectedBackgroundColor ?? colorScheme.surface);

    final effectiveTextStyle = (textStyle ?? typography.xSmallSemiBold)
        .copyWith(
          color: foregroundColor,
          letterSpacing: letterSpacing != null
              ? context.letterSpacing(letterSpacing!)
              : null,
        );

    final labelWidget = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: effectiveTextStyle,
    );

    final hasIcons = icon != null || trailingIcon != null;
    final content = !hasIcons
        ? (centerContent ? Center(child: labelWidget) : labelWidget)
        : Row(
            mainAxisSize: centerContent ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: centerContent
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: iconSize ?? dimens.dim16,
                  color: foregroundColor,
                ),
                SizedBox(width: iconSpacing ?? dimens.dim4),
              ],
              Flexible(child: labelWidget),
              if (trailingIcon != null) ...[
                SizedBox(width: dimens.dim4),
                Icon(
                  trailingIcon,
                  size: trailingIconSize ?? dimens.dim16,
                  color: foregroundColor,
                ),
              ],
            ],
          );

    final chip = AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : AppConstants.stateTransitionDuration,
      curve: Curves.easeOut,
      padding:
          padding ??
          EdgeInsets.symmetric(horizontal: dimens.dim16, vertical: dimens.dim8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius ?? dimens.dim8),
        border: Border.all(
          color: isSelected ? backgroundColor : colors.outlineVariant,
          width: dimens.dim1,
        ),
      ),
      child: content,
    );

    if (onTap == null) return Semantics(label: label, child: chip);
    final interactive = Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: GestureDetector(onTap: onTap, child: chip),
    );
    return usePressScale ? PressScale(child: interactive) : interactive;
  }
}
