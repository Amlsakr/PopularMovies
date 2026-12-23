import 'package:popular_movies/core/theme/string/app_string.dart';

import 'iso_date_parser.dart';

String? _monthShort(ParsedIsoDate date) {
  final month = date.month;
  if (month == null || month < 1 || month > 12) return null;
  return AppString.shortMonths[month - 1];
}

abstract final class AirDateFormatter {
  static String? extractYear(String? raw) => extractIsoYear(raw);

  static String? formatMonthYear(String? raw) {
    final parsed = ParsedIsoDate.tryParse(raw);
    if (parsed == null) return null;
    final monthShort = _monthShort(parsed);
    final yearStr = parsed.year.toString().padLeft(4, '0');
    if (monthShort == null) return yearStr;
    return '$monthShort $yearStr';
  }

  static String? formatFullDate(String? raw) {
    final parsed = ParsedIsoDate.tryParse(raw);
    if (parsed == null) return null;
    final monthShort = _monthShort(parsed);
    final yearStr = parsed.year.toString().padLeft(4, '0');
    if (monthShort == null) return yearStr;
    if (parsed.day == null) return '$monthShort $yearStr';
    return '$monthShort ${parsed.day}, $yearStr';
  }

  static String? formatRunRange({
    String? firstAirDate,
    String? lastAirDate,
    bool inProduction = false,
  }) {
    final first = ParsedIsoDate.tryParse(firstAirDate);
    final last = ParsedIsoDate.tryParse(lastAirDate);

    if (first == null && last == null) return null;
    if (first != null && inProduction) {
      final startLabel =
          formatMonthYear(firstAirDate) ??
          first.year.toString().padLeft(4, '0');
      return '$startLabel${AppString.enDashSeparator}${AppString.presentLabel}';
    }
    if (first != null && last == null) {
      return formatMonthYear(firstAirDate);
    }
    if (first == null && last != null) {
      return formatMonthYear(lastAirDate);
    }

    final f = first!;
    final l = last!;
    final fYear = f.year.toString().padLeft(4, '0');
    final lYear = l.year.toString().padLeft(4, '0');
    final fMonth = _monthShort(f);
    final lMonth = _monthShort(l);

    if (f.year == l.year) {
      if (fMonth != null && lMonth != null) {
        if (f.month == l.month) return '$fMonth $fYear';
        return '$fMonth${AppString.enDashSeparator}$lMonth $fYear';
      }
      return fMonth != null ? '$fMonth $fYear' : fYear;
    }

    final start = fMonth != null ? '$fMonth $fYear' : fYear;
    final end = lMonth != null ? '$lMonth $lYear' : lYear;
    return '$start${AppString.enDashSeparator}$end';
  }
}
