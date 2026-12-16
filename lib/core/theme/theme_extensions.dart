import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/core/theme/typography/app_typography.dart';

import 'colors/app_colors_extension.dart';
import 'dimensions/dimens.dart';
import 'typography/app_typography_extension.dart';

extension AppColorsBuildContextExtension on BuildContext {
  AppColorsExtension get colors =>
      Theme.of(this).extension<AppColorsExtension>() ?? AppTheme.lightColors;
}

extension ThemeContext on BuildContext {
  AppTypographyExtension get typography =>
      Theme.of(this).extension<AppTypographyExtension>() ??
      AppTypographyExtension.fromScale(AppTypography.phone);
}

extension DimensBuildContextExtension on BuildContext {
  Dimens get dimens => Dimens.of(this);
}
