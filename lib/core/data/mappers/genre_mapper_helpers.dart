import 'package:popular_movies/core/domain/entities/genre.dart';

List<Genre> resolveGenres(List<int> genreIds, Map<int, Genre> genreMap) =>
    List<Genre>.unmodifiable(
      genreIds.map((id) => genreMap[id]).whereType<Genre>(),
    );
