import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/formatters/air_date_formatter.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/utils/formatters/runtime_formatter.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

abstract final class MediaMetadataFormatter {
  static String formatYearAndRating({
    required String? year,
    required double rating,
    AppLocalizations? locale,
  }) {
    final starPrefix = locale?.starPrefix ?? AppString.starPrefix;
    final middleDot =
        locale?.middleDotSeparator ?? AppString.middleDotSeparator;
    final rawRating =
        '$starPrefix${CompactNumberFormatter.formatRating(rating)}';
    final ratingLabel = locale?.localeName == 'ar'
        ? '\u2066$rawRating\u2069'
        : rawRating;
    final trimmedYear = year?.trim();
    return trimmedYear == null || trimmedYear.isEmpty
        ? ratingLabel
        : '$trimmedYear$middleDot$ratingLabel';
  }

  static String formatRuntimeAndDate({
    required int? runtimeMinutes,
    required String? date,
    AppLocalizations? locale,
  }) {
    final parts = <String>[
      if (RuntimeFormatter.formatOrNull(runtimeMinutes, locale: locale)
          case final runtime?)
        runtime,
      if (AirDateFormatter.formatFullDate(
            date,
            languageCode: locale?.localeName,
          )
          case final formattedDate?)
        formattedDate,
    ];
    return parts.join(
      locale?.middleDotSeparator ?? AppString.middleDotSeparator,
    );
  }
}
