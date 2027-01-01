import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/formatters/air_date_formatter.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/utils/formatters/iso_date_parser.dart';
import 'package:popular_movies/core/utils/formatters/localized_metadata.dart';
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

  static String formatYearAndLanguage({
    required String? date,
    required String? languageCode,
    required AppLocalizations locale,
  }) {
    final year = locale.yearLabel(extractIsoYear(date));
    final rawLang = languageCode?.trim();
    final lang = (rawLang != null && rawLang.isNotEmpty)
        ? locale.spokenLanguageLabel(
            rawLang,
            rawLang.toUpperCase(),
            rawLang.toUpperCase(),
          )
        : null;
    final parts = <String>[
      if (year != null && year.isNotEmpty) year,
      if (lang != null && lang.isNotEmpty) lang,
    ];
    if (parts.isEmpty) return locale.notAvailable;
    return parts.join(locale.middleDotSeparator);
  }
}
