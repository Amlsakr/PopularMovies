import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

abstract final class CompactNumberFormatter {
  static const int _million = 1000000;
  static const int _thousand = 1000;

  static String format(int count) {
    final safeCount = count < 0 ? 0 : count;
    if (safeCount >= _million) {
      return '${(safeCount / _million).toStringAsFixed(1)}${AppString.compactMillionSuffix}';
    }
    if (safeCount >= _thousand) {
      return '${(safeCount / _thousand).toStringAsFixed(1)}${AppString.compactThousandSuffix}';
    }
    return safeCount.toString();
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

  /// Formats a positive [voteCount] with a singular/plural review suffix, or
  /// returns `''` when [voteCount] is not positive.
  static String formatReviewCount(int voteCount) {
    if (voteCount <= 0) return '';
    final suffix = voteCount == 1
        ? AppString.reviewSingularSuffix
        : AppString.reviewsPluralSuffix;
    return '${format(voteCount)}$suffix';
  }

  /// Formats a positive [value] as a string, or returns [AppString.notAvailable].
  static String formatPositiveInt(int value) =>
      value > 0 ? value.toString() : AppString.notAvailable;

  /// Joins [formatReviewCount] with a non-empty [mediaType] using
  /// [AppString.middleDotSeparator].
  static String formatReviewSummary(int voteCount, String mediaType) {
    final reviewCount = formatReviewCount(voteCount);
    final trimmedType = mediaType.trim();
    final parts = <String>[
      if (reviewCount.isNotEmpty) reviewCount,
      if (trimmedType.isNotEmpty) trimmedType,
    ];
    return parts.join(AppString.middleDotSeparator);
  }
}
