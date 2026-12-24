import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/error/result.dart';

abstract interface class GenreRepository {
  Future<Result<List<Genre>>> getGenres(
    MediaType mediaType, {
    bool forceRefresh = false,
  });

  Future<Map<int, Genre>> resolveGenreMapBestEffort(MediaType mediaType);
}
