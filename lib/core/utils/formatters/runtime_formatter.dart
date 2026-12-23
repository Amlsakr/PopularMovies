import 'package:popular_movies/core/theme/string/app_string.dart';

abstract final class RuntimeFormatter {
  static String? formatOrNull(int? runtimeMinutes) {
    if (runtimeMinutes == null || runtimeMinutes <= 0) return null;
    final hours = runtimeMinutes ~/ 60;
    final minutes = runtimeMinutes % 60;
    if (hours == 0) return '$minutes${AppString.minutesShort}';
    final paddedMinutes = minutes.toString().padLeft(2, '0');
    return '$hours${AppString.hoursShort} $paddedMinutes${AppString.minutesShort}';
  }

  static String format(int? runtimeMinutes) =>
      formatOrNull(runtimeMinutes) ?? AppString.notAvailable;
}
