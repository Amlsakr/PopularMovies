import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/typography/app_typography.dart';
import 'package:popular_movies/core/theme/typography/app_typography_extension.dart';

import 'colors/app_colors_extension.dart';
import 'colors/dark_app_color.dart';
import 'colors/light_app_color.dart';

abstract final class AppTheme {
  static const lightColors = AppColorsExtension(
    shirazApprox: LightAppColor.shirazApprox,
    porcelainApprox: LightAppColor.porcelainApprox,
    governorBayApprox: LightAppColor.governorBayApprox,
    chambrayApprox: LightAppColor.chambrayApprox,
    mirageApprox: LightAppColor.mirageApprox,
    mysticApprox: LightAppColor.mysticApprox,
  );

  static const darkColors = AppColorsExtension(
    shirazApprox: DarkAppColor.shirazApprox,
    porcelainApprox: DarkAppColor.porcelainApprox,
    governorBayApprox: DarkAppColor.governorBayApprox,
    chambrayApprox: DarkAppColor.chambrayApprox,
    mirageApprox: DarkAppColor.mirageApprox,
    mysticApprox: DarkAppColor.mysticApprox,
  );

  static const lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: LightAppColor.shirazApprox,
    onPrimary: Colors.white,
    secondary: LightAppColor.governorBayApprox,
    onSecondary: Colors.white,
    error: Color(0xFFB3261E),
    onError: Colors.white,
    surface: LightAppColor.surface,
    onSurface: LightAppColor.mirageApprox,
  );
  static const darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: DarkAppColor.shirazApprox,
    onPrimary: Colors.white,
    secondary: DarkAppColor.governorBayApprox,
    onSecondary: Colors.white,
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    surface: DarkAppColor.surface,
    onSurface: DarkAppColor.mirageApprox,
  );

  static ThemeData lightTheme({bool isTablet = false}) {
    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      scaffoldBackgroundColor: LightAppColor.background,
      colorScheme: lightColorScheme,
      extensions: [
        lightColors,
        isTablet
            ? AppTypographyExtension.fromScale(AppTypography.tablet)
            : AppTypographyExtension.fromScale(AppTypography.phone),
      ],
    );
  }

  static ThemeData darkTheme({bool isTablet = false}) {
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: DarkAppColor.background,
      colorScheme: darkColorScheme,
      extensions: [
        darkColors,
        isTablet
            ? AppTypographyExtension.fromScale(AppTypography.tablet)
            : AppTypographyExtension.fromScale(AppTypography.phone),
      ],
    );
  }
}
