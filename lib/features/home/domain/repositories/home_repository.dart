import 'package:popular_movies/core/error/result.dart';

import 'package:popular_movies/core/domain/entities/genre.dart';
import '../entities/movie.dart';
import '../entities/movie_category.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import '../entities/tv_show.dart';

abstract interface class HomeRepository {
  /// Fetches a paginated list of movies for the given [category]
  /// (popular, topRated, upcoming, nowPlaying) and enriches each movie's
  /// `genres` using the cached movie genre list.
  Future<Result<PaginatedResult<Movie>>> getMovies({
    required MovieCategory category,
    int page = 1,
  });

  /// Returns all TMDB movie genres.
  /// Reads from in-memory / local cache first unless [forceRefresh] is true,
  /// making it safe to preload during splash or call on demand from Home.
  Future<Result<List<Genre>>> getMovieGenres({bool forceRefresh = false});

  /// Fetches a paginated list of popular TV shows.
  Future<Result<PaginatedResult<TvShow>>> getPopularTvShows({int page = 1});

  /// Returns locally persisted favorite movie IDs.
  Set<int> getFavoriteMovieIds();

  /// Emits whenever locally stored favorites change.
  Stream<void> watchFavoritesChanges();

  /// Persists the given set of favorite movie IDs locally.
  Future<void> saveFavoriteMovieIds(Set<int> movieIds);

  /// Persists a favorite movie snapshot locally.
  Future<void> saveFavoriteMovie(Movie movie);

  /// Removes a movie from local favorites.
  Future<void> removeFavoriteMovie(int movieId);
}
