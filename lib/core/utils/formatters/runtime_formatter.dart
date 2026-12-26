import 'package:intl/intl.dart';
import 'package:popular_movies/l10n/app_localizations_en.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

abstract final class RuntimeFormatter {
  static String? formatOrNull(int? runtimeMinutes, {AppLocalizations? locale}) {
    if (runtimeMinutes == null || runtimeMinutes <= 0) return null;
    final hours = runtimeMinutes ~/ 60;
    final minutes = runtimeMinutes % 60;
    final l10n = locale ?? AppLocalizationsEn();
    final number = NumberFormat('0', l10n.localeName);
    if (hours == 0) return l10n.runtimeMinutes(number.format(minutes));
    return l10n.runtimeHoursMinutes(
      number.format(hours),
      NumberFormat('00', l10n.localeName).format(minutes),
    );
  }

  static String format(int? runtimeMinutes, {AppLocalizations? locale}) =>
      formatOrNull(runtimeMinutes, locale: locale) ??
      locale?.notAvailable ??
      AppString.notAvailable;
}
