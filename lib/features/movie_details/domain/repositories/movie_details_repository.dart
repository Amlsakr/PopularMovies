import 'package:popular_movies/core/error/result.dart';

import '../entities/movie_details.dart';

abstract interface class MovieDetailsRepository {
  Future<Result<MovieDetails>> getMovieDetails(
    int movieId, {
    bool forceRefresh = false,
  });

  Set<int> getFavoriteMovieIds();

  Future<void> saveFavoriteMovieIds(Set<int> movieIds);

  Future<void> saveFavoriteMovie(MovieDetails details);

  Future<void> removeFavoriteMovie(int movieId);
}
