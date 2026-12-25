import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/formatters/air_date_formatter.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/utils/formatters/runtime_formatter.dart';

abstract final class MediaMetadataFormatter {
  static String formatYearAndRating({
    required String? year,
    required double rating,
  }) {
    final ratingLabel =
        '${AppString.starPrefix}${CompactNumberFormatter.formatRating(rating)}';
    final trimmedYear = year?.trim();
    return trimmedYear == null || trimmedYear.isEmpty
        ? ratingLabel
        : '$trimmedYear${AppString.middleDotSeparator}$ratingLabel';
  }

  static String formatRuntimeAndDate({
    required int? runtimeMinutes,
    required String? date,
  }) {
    final parts = <String>[
      if (RuntimeFormatter.formatOrNull(runtimeMinutes) case final runtime?)
        runtime,
      if (AirDateFormatter.formatFullDate(date) case final formattedDate?)
        formattedDate,
    ];
    return parts.join(AppString.middleDotSeparator);
  }
}
