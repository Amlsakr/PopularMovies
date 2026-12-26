import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

class AppSettingsSection extends StatelessWidget {
  const AppSettingsSection({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    return Container(
      padding: EdgeInsets.only(bottom: dimens.dim12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colors.outlineVariant.withValues(
              alpha: AppConstants.dividerOpacity,
            ),
            width: dimens.dim1,
          ),
        ),
      ),
      child: child,
    );
  }
}
