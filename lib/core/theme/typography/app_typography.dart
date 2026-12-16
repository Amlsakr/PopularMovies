import 'package:popular_movies/core/theme/typography/typography_scale.dart';

abstract final class AppTypography {
  static const String sfProText = 'SFProText';
  static const String proximaNovaAlt = 'ProximaNovaAlt';

  static const phone = TypographyScale(
    xxSmall: 10,
    xSmall: 12,
    small: 14,
    medium: 16,
    large: 18,
    xLarge: 20,
    xxLarge: 22,
    xxxLarge: 24,
    display: 30,
  );

  static const tablet = TypographyScale(
    xxSmall: 15,
    xSmall: 18,
    small: 21,
    medium: 24,
    large: 27,
    xLarge: 30,
    xxLarge: 33,
    xxxLarge: 36,
    display: 45,
  );
}
