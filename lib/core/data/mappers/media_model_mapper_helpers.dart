import 'package:popular_movies/core/utils/formatters/string_helpers.dart';

String resolvePreferredTitle(String? primary, String? fallback) =>
    nonEmptyOrNull(primary) ?? nonEmptyOrNull(fallback) ?? '';

List<int> immutableIds(Iterable<int> ids) => List<int>.unmodifiable(ids);
