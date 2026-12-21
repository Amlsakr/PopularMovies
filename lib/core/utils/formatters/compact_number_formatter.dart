import 'package:popular_movies/core/theme/string/app_string.dart';

abstract final class CompactNumberFormatter {
  static const int _million = 1000000;
  static const int _thousand = 1000;

  static String format(int count) {
    if (count >= _million) {
      return '${(count / _million).toStringAsFixed(1)}${AppString.compactMillionSuffix}';
    }
    if (count >= _thousand) {
      return '${(count / _thousand).toStringAsFixed(1)}${AppString.compactThousandSuffix}';
    }
    return count.toString();
  }
}
