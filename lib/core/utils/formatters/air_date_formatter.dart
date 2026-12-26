import 'dart:ui' show Locale;
import 'package:intl/intl.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import 'iso_date_parser.dart';

abstract final class AirDateFormatter {
  static String? extractYear(String? raw) => extractIsoYear(raw);

  static String _monthYear(ParsedIsoDate date, String language) {
    if (date.month == null) {
      return NumberFormat('0000', language).format(date.year);
    }
    return DateFormat.yMMM(language).format(DateTime(date.year, date.month!));
  }

  static String? formatMonthYear(String? raw, {String? languageCode}) {
    final date = ParsedIsoDate.tryParse(raw);
    return date == null ? null : _monthYear(date, languageCode ?? 'en');
  }

  static String? formatFullDate(String? raw, {String? languageCode}) {
    final date = ParsedIsoDate.tryParse(raw);
    if (date == null) return null;
    final language = languageCode ?? 'en';
    if (date.day == null) return _monthYear(date, language);
    return DateFormat.yMMMd(
      language,
    ).format(DateTime(date.year, date.month!, date.day!));
  }

  static String? formatRunRange({
    String? firstAirDate,
    String? lastAirDate,
    bool inProduction = false,
    AppLocalizations? locale,
    String? languageCode,
  }) {
    final first = ParsedIsoDate.tryParse(firstAirDate);
    final last = ParsedIsoDate.tryParse(lastAirDate);
    final lang = languageCode ?? locale?.localeName ?? 'en';
    final messages = locale ?? lookupAppLocalizations(Locale(lang));
    if (first == null) return last == null ? null : _monthYear(last, lang);
    final start = _monthYear(first, lang);
    if (inProduction) return messages.dateRange(start, messages.presentLabel);
    if (last == null) return start;
    if (first.year == last.year) {
      if (first.month == null ||
          last.month == null ||
          first.month == last.month) {
        return start;
      }
      final startMonth = DateFormat.MMM(
        lang,
      ).format(DateTime(first.year, first.month!));
      return messages.dateRange(startMonth, _monthYear(last, lang));
    }
    return messages.dateRange(start, _monthYear(last, lang));
  }
}
