import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/core/theme/typography/app_typography.dart';

import 'colors/app_colors_extension.dart';
import 'dimensions/dimens.dart';
import 'typography/app_typography_extension.dart';

extension AppColorsBuildContextExtension on BuildContext {
  AppColorsExtension get colors {
    final theme = Theme.of(this);
    return theme.extension<AppColorsExtension>() ??
        (theme.brightness == Brightness.dark
            ? AppTheme.darkColors
            : AppTheme.lightColors);
  }
}

extension ThemeContext on BuildContext {
  AppTypographyExtension get typography =>
      Theme.of(this).extension<AppTypographyExtension>() ??
      AppTypographyExtension.fromScale(AppTypography.phone);

  /// Returns `0` in RTL locales so cursive Arabic glyphs stay connected.
  double letterSpacing(double ltrValue) =>
      Directionality.of(this) == TextDirection.rtl ? 0 : ltrValue;
}

extension DimensBuildContextExtension on BuildContext {
  Dimens get dimens => Dimens.of(this);
}
