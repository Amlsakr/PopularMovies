import 'package:popular_movies/core/theme/string/app_string.dart';

String? nonEmptyOrNull(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed;
}

String joinNonEmpty(
  Iterable<String> values, {
  String separator = AppString.middleDotSeparator,
}) {
  return values
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .join(separator);
}

/// Resolves a single primary language label from [spokenLanguageLabels],
/// falling back to uppercased [originalLanguage], or [fallback] if both are
/// empty.
String resolvePrimaryLanguageLabel(
  Iterable<String> spokenLanguageLabels,
  String originalLanguage, {
  String fallback = AppString.notAvailable,
}) {
  for (final raw in spokenLanguageLabels) {
    final trimmed = raw.trim();
    if (trimmed.isNotEmpty) return trimmed;
  }
  final original = originalLanguage.trim();
  if (original.isNotEmpty) return original.toUpperCase();
  return fallback;
}

/// Joins all non-empty [spokenLanguageLabels] with [separator], falling back
/// to uppercased [originalLanguage], or `''` if both are empty.
String resolveJoinedLanguageLabel(
  Iterable<String> spokenLanguageLabels,
  String originalLanguage, {
  String separator = AppString.middleDotSeparator,
}) {
  final joined = joinNonEmpty(spokenLanguageLabels, separator: separator);
  if (joined.isNotEmpty) return joined;
  final original = originalLanguage.trim();
  if (original.isNotEmpty) return original.toUpperCase();
  return '';
}
