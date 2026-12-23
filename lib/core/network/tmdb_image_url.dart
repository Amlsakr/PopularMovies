import 'package:popular_movies/core/network/api_constants.dart';

String? resolveTmdbImageUrl(String? path) {
  final trimmed = path?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return '${ApiConstants.imageBaseUrl}$trimmed';
}
