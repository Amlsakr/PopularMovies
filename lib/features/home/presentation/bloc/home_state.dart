import 'package:equatable/equatable.dart';

import 'package:popular_movies/core/domain/entities/genre.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_category.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';

enum HomeLoadStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  const HomeState({
    this.selectedCategory = MovieCategory.popular,
    this.genres = const [],
    this.selectedGenreId,
    this.moviesStatus = HomeLoadStatus.initial,
    this.movies = const [],
    this.moviesPage = 1,
    this.hasMoreMovies = false,
    this.isLoadingMoreMovies = false,
    this.moviesErrorMessage,
    this.tvShowsStatus = HomeLoadStatus.initial,
    this.tvShows = const [],
    this.tvShowsPage = 1,
    this.hasMoreTvShows = false,
    this.isLoadingMoreTvShows = false,
    this.tvShowsErrorMessage,
    this.favoriteMovieIds = const {},
    this.favoriteTvShowIds = const {},
    this.isRefreshing = false,
    this.paginationErrorMessage,
    this.paginationErrorNonce = 0,
  });

  final MovieCategory selectedCategory;
  final List<Genre> genres;
  final int? selectedGenreId;

  final HomeLoadStatus moviesStatus;
  final List<Movie> movies;
  final int moviesPage;
  final bool hasMoreMovies;
  final bool isLoadingMoreMovies;
  final String? moviesErrorMessage;

  final HomeLoadStatus tvShowsStatus;
  final List<TvShow> tvShows;
  final int tvShowsPage;
  final bool hasMoreTvShows;
  final bool isLoadingMoreTvShows;
  final String? tvShowsErrorMessage;

  final Set<int> favoriteMovieIds;
  final Set<int> favoriteTvShowIds;
  final bool isRefreshing;
  final String? paginationErrorMessage;
  final int paginationErrorNonce;

  List<Movie> get filteredMovies {
    if (selectedGenreId == null) return movies;
    return movies
        .where((movie) => movie.hasGenre(selectedGenreId!))
        .toList(growable: false);
  }

  HomeState copyWith({
    MovieCategory? selectedCategory,
    List<Genre>? genres,
    int? selectedGenreId,
    bool clearSelectedGenre = false,
    HomeLoadStatus? moviesStatus,
    List<Movie>? movies,
    int? moviesPage,
    bool? hasMoreMovies,
    bool? isLoadingMoreMovies,
    String? moviesErrorMessage,
    bool clearMoviesError = false,
    HomeLoadStatus? tvShowsStatus,
    List<TvShow>? tvShows,
    int? tvShowsPage,
    bool? hasMoreTvShows,
    bool? isLoadingMoreTvShows,
    String? tvShowsErrorMessage,
    bool clearTvShowsError = false,
    Set<int>? favoriteMovieIds,
    Set<int>? favoriteTvShowIds,
    bool? isRefreshing,
    String? paginationErrorMessage,
    bool clearPaginationError = false,
    int? paginationErrorNonce,
  }) {
    return HomeState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      genres: genres ?? this.genres,
      selectedGenreId: clearSelectedGenre
          ? null
          : (selectedGenreId ?? this.selectedGenreId),
      moviesStatus: moviesStatus ?? this.moviesStatus,
      movies: movies ?? this.movies,
      moviesPage: moviesPage ?? this.moviesPage,
      hasMoreMovies: hasMoreMovies ?? this.hasMoreMovies,
      isLoadingMoreMovies: isLoadingMoreMovies ?? this.isLoadingMoreMovies,
      moviesErrorMessage: clearMoviesError
          ? null
          : (moviesErrorMessage ?? this.moviesErrorMessage),
      tvShowsStatus: tvShowsStatus ?? this.tvShowsStatus,
      tvShows: tvShows ?? this.tvShows,
      tvShowsPage: tvShowsPage ?? this.tvShowsPage,
      hasMoreTvShows: hasMoreTvShows ?? this.hasMoreTvShows,
      isLoadingMoreTvShows: isLoadingMoreTvShows ?? this.isLoadingMoreTvShows,
      tvShowsErrorMessage: clearTvShowsError
          ? null
          : (tvShowsErrorMessage ?? this.tvShowsErrorMessage),
      favoriteMovieIds: favoriteMovieIds ?? this.favoriteMovieIds,
      favoriteTvShowIds: favoriteTvShowIds ?? this.favoriteTvShowIds,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      paginationErrorMessage: clearPaginationError
          ? null
          : (paginationErrorMessage ?? this.paginationErrorMessage),
      paginationErrorNonce: paginationErrorNonce ?? this.paginationErrorNonce,
    );
  }

  @override
  List<Object?> get props => [
    selectedCategory,
    genres,
    selectedGenreId,
    moviesStatus,
    movies,
    moviesPage,
    hasMoreMovies,
    isLoadingMoreMovies,
    moviesErrorMessage,
    tvShowsStatus,
    tvShows,
    tvShowsPage,
    hasMoreTvShows,
    isLoadingMoreTvShows,
    tvShowsErrorMessage,
    favoriteMovieIds,
    favoriteTvShowIds,
    isRefreshing,
    paginationErrorMessage,
    paginationErrorNonce,
  ];
}
