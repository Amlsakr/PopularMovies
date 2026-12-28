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
    rhinoApprox: LightAppColor.rhinoApprox,
    doveGrayApprox: LightAppColor.doveGrayApprox,
    crimsonApprox: LightAppColor.crimsonApprox,
    glassOverlay: LightAppColor.glassOverlay,
    cardShadow: LightAppColor.cardShadow,
    navBarShadow: LightAppColor.navBarShadow,
    navBarInactive: LightAppColor.navBarInactive,
    outline: LightAppColor.outline,
    outlineVariant: LightAppColor.outlineVariant,
    surfaceContainer: LightAppColor.surfaceContainer,
    scrimOverlay: LightAppColor.scrimOverlay,
    badgeScrim: LightAppColor.badgeScrim,
    ironApprox: LightAppColor.ironApprox,
    dustyGrayApprox: LightAppColor.dustyGrayApprox,
    mutedText: LightAppColor.mutedText,
    scrimForeground: LightAppColor.scrimForeground,
  );

  static const darkColors = AppColorsExtension(
    shirazApprox: DarkAppColor.shirazApprox,
    porcelainApprox: DarkAppColor.porcelainApprox,
    governorBayApprox: DarkAppColor.governorBayApprox,
    chambrayApprox: DarkAppColor.chambrayApprox,
    mirageApprox: DarkAppColor.mirageApprox,
    mysticApprox: DarkAppColor.mysticApprox,
    rhinoApprox: DarkAppColor.rhinoApprox,
    doveGrayApprox: DarkAppColor.doveGrayApprox,
    crimsonApprox: DarkAppColor.crimsonApprox,
    glassOverlay: DarkAppColor.glassOverlay,
    cardShadow: DarkAppColor.cardShadow,
    navBarShadow: DarkAppColor.navBarShadow,
    navBarInactive: DarkAppColor.navBarInactive,
    outline: DarkAppColor.outline,
    outlineVariant: DarkAppColor.outlineVariant,
    surfaceContainer: DarkAppColor.surfaceContainer,
    scrimOverlay: DarkAppColor.scrimOverlay,
    badgeScrim: DarkAppColor.badgeScrim,
    ironApprox: DarkAppColor.ironApprox,
    dustyGrayApprox: DarkAppColor.dustyGrayApprox,
    mutedText: DarkAppColor.mutedText,
    scrimForeground: DarkAppColor.scrimForeground,
  );

  static const lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: LightAppColor.shirazApprox,
    onPrimary: Colors.white,
    secondary: LightAppColor.governorBayApprox,
    onSecondary: Colors.white,
    error: LightAppColor.error,
    onError: LightAppColor.onError,
    surface: LightAppColor.surface,
    onSurface: LightAppColor.mirageApprox,
  );
  static const darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: DarkAppColor.shirazApprox,
    onPrimary: Colors.white,
    secondary: DarkAppColor.governorBayApprox,
    onSecondary: DarkAppColor.background,
    error: DarkAppColor.error,
    onError: DarkAppColor.onError,
    surface: DarkAppColor.surface,
    onSurface: DarkAppColor.mirageApprox,
  );

  static ThemeData lightTheme({bool isTablet = false}) {
    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      scaffoldBackgroundColor: LightAppColor.background,
      colorScheme: lightColorScheme,
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: LightAppColor.mirageApprox,
        contentTextStyle: TextStyle(color: LightAppColor.surface),
        actionTextColor: DarkAppColor.governorBayApprox,
        behavior: SnackBarBehavior.floating,
      ),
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
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: DarkAppColor.mirageApprox,
        contentTextStyle: TextStyle(color: DarkAppColor.background),
        actionTextColor: LightAppColor.governorBayApprox,
        behavior: SnackBarBehavior.floating,
      ),
      extensions: [
        darkColors,
        isTablet
            ? AppTypographyExtension.fromScale(AppTypography.tablet)
            : AppTypographyExtension.fromScale(AppTypography.phone),
      ],
    );
  }
}
