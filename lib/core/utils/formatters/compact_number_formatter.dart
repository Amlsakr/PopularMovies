import 'package:intl/intl.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

abstract final class CompactNumberFormatter {
  static const int _million = 1000000;
  static const int _thousand = 1000;

  static String format(int count, {AppLocalizations? locale}) {
    final safeCount = count < 0 ? 0 : count;
    final language = locale?.localeName ?? 'en';
    if (safeCount < _thousand) {
      return NumberFormat('0', language).format(safeCount);
    }
    final millions = safeCount >= _million;
    final divisor = millions ? _million : _thousand;
    final suffix = millions
        ? locale?.compactMillionSuffix ?? AppString.compactMillionSuffix
        : locale?.compactThousandSuffix ?? AppString.compactThousandSuffix;
    return NumberFormat('0.0', language).format(safeCount / divisor) + suffix;
  }

  /// Clamps [voteAverage] to `[AppConstants.minRating, AppConstants.maxRating]`
  /// and formats it to one decimal place.
  static String formatRating(double voteAverage) {
    if (!voteAverage.isFinite) {
      return AppConstants.minRating.toStringAsFixed(1);
    }
    final clamped = voteAverage.clamp(
      AppConstants.minRating,
      AppConstants.maxRating,
    );
    return clamped.toStringAsFixed(1);
  }

  /// Formats a positive [voteCount] with a localized review suffix, or
  /// returns `''` when [voteCount] is not positive.
  static String formatReviewCount(int voteCount, {AppLocalizations? locale}) {
    if (voteCount <= 0) return '';
    final formatted = format(voteCount, locale: locale);
    if (locale != null) {
      return locale.reviewsCount(voteCount, formatted);
    }
    final suffix = voteCount == 1
        ? AppString.reviewSingularSuffix
        : AppString.reviewsPluralSuffix;
    return '$formatted$suffix';
  }

  /// Formats a positive [value] as a string, or returns [AppString.notAvailable].
  static String formatPositiveInt(int value, {AppLocalizations? locale}) =>
      value > 0
      ? NumberFormat('0', locale?.localeName ?? 'en').format(value)
      : (locale?.notAvailable ?? AppString.notAvailable);

  /// Joins [formatReviewCount] with a non-empty [mediaType] using
  /// [AppString.middleDotSeparator].
  static String formatReviewSummary(
    int voteCount,
    String mediaType, {
    AppLocalizations? locale,
  }) {
    final reviewCount = formatReviewCount(voteCount, locale: locale);
    final trimmedType = mediaType.trim();
    final parts = <String>[
      if (reviewCount.isNotEmpty) reviewCount,
      if (trimmedType.isNotEmpty) trimmedType,
    ];
    return parts.join(
      locale?.middleDotSeparator ?? AppString.middleDotSeparator,
    );
  }
}
