import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/app_pill_button.dart';
import 'package:popular_movies/core/widgets/app_settings_section.dart';

class AppSegmentedOption {
  const AppSegmentedOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;
}

class AppSegmentedControl extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.label,
    required this.firstOption,
    required this.secondOption,
  });

  final String label;
  final AppSegmentedOption firstOption;
  final AppSegmentedOption secondOption;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;

    return AppSettingsSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: typography.xSmallSemiBold.copyWith(color: colors.mutedText),
          ),
          SizedBox(height: dimens.dim8),
          Row(
            children: [
              Expanded(child: _OptionButton(option: firstOption)),
              SizedBox(width: dimens.dim8),
              Expanded(child: _OptionButton(option: secondOption)),
            ],
          ),
        ],
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({required this.option});

  final AppSegmentedOption option;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppPillButton(
      label: option.label,
      icon: option.icon,
      iconSize: dimens.dim16,
      isSelected: option.isSelected,
      onTap: option.onTap,
      borderRadius: dimens.dim8,
      padding: EdgeInsets.symmetric(
        vertical: dimens.dim8,
        horizontal: dimens.dim12,
      ),
      unselectedBackgroundColor: isDark
          ? colors.surfaceContainer
          : colorScheme.surface,
      unselectedForegroundColor: colors.mutedText,
      centerContent: true,
    );
  }
}
