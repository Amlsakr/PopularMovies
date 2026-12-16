import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/typography/typography_scale.dart';

import 'app_typography.dart';

@immutable
class AppTypographyExtension extends ThemeExtension<AppTypographyExtension> {
  final TextStyle mediumRegular;
  final TextStyle largeHeavy;
  final TextStyle mediumSemiBold;
  final TextStyle xxLargeBold;
  final TextStyle smallRegular;
  final TextStyle xSmallRegular;
  final TextStyle xSmallSemiBold;
  final TextStyle xxSmallRegular;
  final TextStyle largeRegular;
  final TextStyle smallHeavy;
  final TextStyle largeSemiBold;
  final TextStyle smallSemiBold;
  final TextStyle displayHeavy;
  final TextStyle xSmallMedium;
  final TextStyle xxxLargeSemiBold;
  final TextStyle xLargeSemiBold;
  final TextStyle xxLargeSemiBold;

  final TextStyle xSmallBoldProxima;
  final TextStyle xxLargeBoldProxima;

  const AppTypographyExtension({
    required this.mediumRegular,
    required this.largeHeavy,
    required this.mediumSemiBold,
    required this.xxLargeBold,
    required this.smallRegular,
    required this.xSmallRegular,
    required this.xSmallSemiBold,
    required this.xxSmallRegular,
    required this.largeRegular,
    required this.smallHeavy,
    required this.largeSemiBold,
    required this.smallSemiBold,
    required this.displayHeavy,
    required this.xSmallMedium,
    required this.xxxLargeSemiBold,
    required this.xLargeSemiBold,
    required this.xxLargeSemiBold,
    required this.xSmallBoldProxima,
    required this.xxLargeBoldProxima,
  });

  factory AppTypographyExtension.fromScale(TypographyScale scale) {
    return AppTypographyExtension(
      mediumRegular: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w400,
        fontSize: scale.medium,
      ),
      largeHeavy: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w900,
        fontSize: scale.large,
      ),
      mediumSemiBold: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w600,
        fontSize: scale.medium,
      ),
      xxLargeBold: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w700,
        fontSize: scale.xxLarge,
      ),
      smallRegular: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w400,
        fontSize: scale.small,
      ),
      xSmallRegular: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w400,
        fontSize: scale.xSmall,
      ),
      xSmallSemiBold: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w600,
        fontSize: scale.xSmall,
      ),
      xxSmallRegular: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w400,
        fontSize: scale.xxSmall,
      ),
      largeRegular: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w400,
        fontSize: scale.large,
      ),
      smallHeavy: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w900,
        fontSize: scale.small,
      ),
      largeSemiBold: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w600,
        fontSize: scale.large,
      ),
      smallSemiBold: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w600,
        fontSize: scale.small,
      ),
      displayHeavy: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w900,
        fontSize: scale.display,
      ),
      xSmallMedium: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w500,
        fontSize: scale.xSmall,
      ),
      xxxLargeSemiBold: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w600,
        fontSize: scale.xxxLarge,
      ),
      xLargeSemiBold: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w600,
        fontSize: scale.xLarge,
      ),
      xxLargeSemiBold: TextStyle(
        fontFamily: AppTypography.sfProText,
        fontWeight: FontWeight.w600,
        fontSize: scale.xxLarge,
      ),
      xSmallBoldProxima: TextStyle(
        fontFamily: AppTypography.proximaNovaAlt,
        fontWeight: FontWeight.w700,
        fontSize: scale.xSmall,
      ),
      xxLargeBoldProxima: TextStyle(
        fontFamily: AppTypography.proximaNovaAlt,
        fontWeight: FontWeight.w700,
        fontSize: scale.xxLarge,
      ),
    );
  }

  @override
  AppTypographyExtension copyWith({
    TextStyle? mediumRegular,
    TextStyle? largeHeavy,
    TextStyle? mediumSemiBold,
    TextStyle? xxLargeBold,
    TextStyle? smallRegular,
    TextStyle? xSmallRegular,
    TextStyle? xSmallSemiBold,
    TextStyle? xxSmallRegular,
    TextStyle? largeRegular,
    TextStyle? smallHeavy,
    TextStyle? largeSemiBold,
    TextStyle? smallSemiBold,
    TextStyle? displayHeavy,
    TextStyle? xSmallMedium,
    TextStyle? xxxLargeSemiBold,
    TextStyle? xLargeSemiBold,
    TextStyle? xxLargeSemiBold,

    TextStyle? xSmallBoldProxima,
    TextStyle? xxLargeBoldProxima,
  }) {
    return AppTypographyExtension(
      mediumRegular: mediumRegular ?? this.mediumRegular,
      largeHeavy: largeHeavy ?? this.largeHeavy,
      mediumSemiBold: mediumSemiBold ?? this.mediumSemiBold,
      xxLargeBold: xxLargeBold ?? this.xxLargeBold,
      smallRegular: smallRegular ?? this.smallRegular,
      xSmallRegular: xSmallRegular ?? this.xSmallRegular,
      xSmallSemiBold: xSmallSemiBold ?? this.xSmallSemiBold,
      xxSmallRegular: xxSmallRegular ?? this.xxSmallRegular,
      largeRegular: largeRegular ?? this.largeRegular,
      smallHeavy: smallHeavy ?? this.smallHeavy,
      largeSemiBold: largeSemiBold ?? this.largeSemiBold,
      smallSemiBold: smallSemiBold ?? this.smallSemiBold,
      displayHeavy: displayHeavy ?? this.displayHeavy,
      xSmallMedium: xSmallMedium ?? this.xSmallMedium,
      xxxLargeSemiBold: xxxLargeSemiBold ?? this.xxxLargeSemiBold,
      xLargeSemiBold: xLargeSemiBold ?? this.xLargeSemiBold,
      xxLargeSemiBold: xxLargeSemiBold ?? this.xxLargeSemiBold,
      xSmallBoldProxima: xSmallBoldProxima ?? this.xSmallBoldProxima,
      xxLargeBoldProxima: xxLargeBoldProxima ?? this.xxLargeBoldProxima,
    );
  }

  @override
  AppTypographyExtension lerp(
    covariant ThemeExtension<AppTypographyExtension>? other,
    double t,
  ) {
    if (other is! AppTypographyExtension) {
      return this;
    }

    return AppTypographyExtension(
      mediumRegular: TextStyle.lerp(mediumRegular, other.mediumRegular, t)!,
      largeHeavy: TextStyle.lerp(largeHeavy, other.largeHeavy, t)!,
      mediumSemiBold: TextStyle.lerp(mediumSemiBold, other.mediumSemiBold, t)!,
      xxLargeBold: TextStyle.lerp(xxLargeBold, other.xxLargeBold, t)!,
      smallRegular: TextStyle.lerp(smallRegular, other.smallRegular, t)!,
      xSmallRegular: TextStyle.lerp(xSmallRegular, other.xSmallRegular, t)!,
      xSmallSemiBold: TextStyle.lerp(xSmallSemiBold, other.xSmallSemiBold, t)!,
      xxSmallRegular: TextStyle.lerp(xxSmallRegular, other.xxSmallRegular, t)!,
      largeRegular: TextStyle.lerp(largeRegular, other.largeRegular, t)!,
      smallHeavy: TextStyle.lerp(smallHeavy, other.smallHeavy, t)!,
      largeSemiBold: TextStyle.lerp(largeSemiBold, other.largeSemiBold, t)!,
      smallSemiBold: TextStyle.lerp(smallSemiBold, other.smallSemiBold, t)!,
      displayHeavy: TextStyle.lerp(displayHeavy, other.displayHeavy, t)!,
      xSmallMedium: TextStyle.lerp(xSmallMedium, other.xSmallMedium, t)!,
      xxxLargeSemiBold: TextStyle.lerp(
        xxxLargeSemiBold,
        other.xxxLargeSemiBold,
        t,
      )!,
      xLargeSemiBold: TextStyle.lerp(xLargeSemiBold, other.xLargeSemiBold, t)!,
      xxLargeSemiBold: TextStyle.lerp(
        xxLargeSemiBold,
        other.xxLargeSemiBold,
        t,
      )!,
      xSmallBoldProxima: TextStyle.lerp(
        xSmallBoldProxima,
        other.xSmallBoldProxima,
        t,
      )!,
      xxLargeBoldProxima: TextStyle.lerp(
        xxLargeBoldProxima,
        other.xxLargeBoldProxima,
        t,
      )!,
    );
  }
}
