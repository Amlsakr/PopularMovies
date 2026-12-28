import 'package:equatable/equatable.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';

import '../../domain/entities/watchlist_media.dart';

enum WatchlistStatus { initial, loading, success, failure }

enum WatchlistFeedbackType { added, removed }

class WatchlistState extends Equatable {
  const WatchlistState({
    this.selectedMediaType = MediaType.movie,
    this.moviesStatus = WatchlistStatus.initial,
    this.tvShowsStatus = WatchlistStatus.initial,
    this.movies = const [],
    this.tvShows = const [],
    this.moviesPage = 0,
    this.moviesTotalPages = 1,
    this.tvShowsPage = 0,
    this.tvShowsTotalPages = 1,
    this.moviesTotalResults = 0,
    this.tvShowsTotalResults = 0,
    this.isLoadingMoreMovies = false,
    this.isLoadingMoreTvShows = false,
    this.moviesErrorMessage,
    this.tvShowsErrorMessage,
    this.bookmarkedKeys = const {},
    this.inFlightKeys = const {},
    this.errorMessage,
    this.errorNonce = 0,
    this.paginationErrorMessage,
    this.paginationErrorNonce = 0,
    this.feedbackType,
    this.feedbackNonce = 0,
    this.scrollResetNonce = 0,
  });

  final MediaType selectedMediaType;
  final WatchlistStatus moviesStatus;
  final WatchlistStatus tvShowsStatus;
  final List<WatchlistMedia> movies;
  final List<WatchlistMedia> tvShows;
  final int moviesPage;
  final int moviesTotalPages;
  final int tvShowsPage;
  final int tvShowsTotalPages;
  final int moviesTotalResults;
  final int tvShowsTotalResults;
  final bool isLoadingMoreMovies;
  final bool isLoadingMoreTvShows;
  final String? moviesErrorMessage;
  final String? tvShowsErrorMessage;
  final Set<WatchlistKey> bookmarkedKeys;
  final Set<WatchlistKey> inFlightKeys;
  final String? errorMessage;
  final int errorNonce;
  final String? paginationErrorMessage;
  final int paginationErrorNonce;
  final WatchlistFeedbackType? feedbackType;
  final int feedbackNonce;
  final int scrollResetNonce;

  WatchlistStatus get activeStatus =>
      selectedMediaType == MediaType.movie ? moviesStatus : tvShowsStatus;

  List<WatchlistMedia> get visibleItems =>
      selectedMediaType == MediaType.movie ? movies : tvShows;

  String? get activeErrorMessage => selectedMediaType == MediaType.movie
      ? moviesErrorMessage
      : tvShowsErrorMessage;

  bool get hasMoreMovies => moviesPage < moviesTotalPages;
  bool get hasMoreTvShows => tvShowsPage < tvShowsTotalPages;

  bool get activeHasMore =>
      selectedMediaType == MediaType.movie ? hasMoreMovies : hasMoreTvShows;

  bool get activeIsLoadingMore => selectedMediaType == MediaType.movie
      ? isLoadingMoreMovies
      : isLoadingMoreTvShows;

  int get activeCount => selectedMediaType == MediaType.movie
      ? (moviesTotalResults > movies.length
            ? moviesTotalResults
            : movies.length)
      : (tvShowsTotalResults > tvShows.length
            ? tvShowsTotalResults
            : tvShows.length);

  bool isInWatchlist(MediaType mediaType, int mediaId) =>
      bookmarkedKeys.contains((mediaType, mediaId));

  WatchlistState copyWith({
    MediaType? selectedMediaType,
    WatchlistStatus? moviesStatus,
    WatchlistStatus? tvShowsStatus,
    List<WatchlistMedia>? movies,
    List<WatchlistMedia>? tvShows,
    int? moviesPage,
    int? moviesTotalPages,
    int? tvShowsPage,
    int? tvShowsTotalPages,
    int? moviesTotalResults,
    int? tvShowsTotalResults,
    bool? isLoadingMoreMovies,
    bool? isLoadingMoreTvShows,
    String? moviesErrorMessage,
    bool clearMoviesError = false,
    String? tvShowsErrorMessage,
    bool clearTvShowsError = false,
    Set<WatchlistKey>? bookmarkedKeys,
    Set<WatchlistKey>? inFlightKeys,
    String? errorMessage,
    bool clearError = false,
    int? errorNonce,
    String? paginationErrorMessage,
    int? paginationErrorNonce,
    WatchlistFeedbackType? feedbackType,
    int? feedbackNonce,
    int? scrollResetNonce,
  }) {
    return WatchlistState(
      selectedMediaType: selectedMediaType ?? this.selectedMediaType,
      moviesStatus: moviesStatus ?? this.moviesStatus,
      tvShowsStatus: tvShowsStatus ?? this.tvShowsStatus,
      movies: movies ?? this.movies,
      tvShows: tvShows ?? this.tvShows,
      moviesPage: moviesPage ?? this.moviesPage,
      moviesTotalPages: moviesTotalPages ?? this.moviesTotalPages,
      tvShowsPage: tvShowsPage ?? this.tvShowsPage,
      tvShowsTotalPages: tvShowsTotalPages ?? this.tvShowsTotalPages,
      moviesTotalResults: moviesTotalResults ?? this.moviesTotalResults,
      tvShowsTotalResults: tvShowsTotalResults ?? this.tvShowsTotalResults,
      isLoadingMoreMovies: isLoadingMoreMovies ?? this.isLoadingMoreMovies,
      isLoadingMoreTvShows: isLoadingMoreTvShows ?? this.isLoadingMoreTvShows,
      moviesErrorMessage: clearMoviesError
          ? null
          : (moviesErrorMessage ?? this.moviesErrorMessage),
      tvShowsErrorMessage: clearTvShowsError
          ? null
          : (tvShowsErrorMessage ?? this.tvShowsErrorMessage),
      bookmarkedKeys: bookmarkedKeys ?? this.bookmarkedKeys,
      inFlightKeys: inFlightKeys ?? this.inFlightKeys,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorNonce: errorNonce ?? this.errorNonce,
      paginationErrorMessage:
          paginationErrorMessage ?? this.paginationErrorMessage,
      paginationErrorNonce: paginationErrorNonce ?? this.paginationErrorNonce,
      feedbackType: feedbackType ?? this.feedbackType,
      feedbackNonce: feedbackNonce ?? this.feedbackNonce,
      scrollResetNonce: scrollResetNonce ?? this.scrollResetNonce,
    );
  }

  @override
  List<Object?> get props => [
    selectedMediaType,
    moviesStatus,
    tvShowsStatus,
    movies,
    tvShows,
    moviesPage,
    moviesTotalPages,
    tvShowsPage,
    tvShowsTotalPages,
    moviesTotalResults,
    tvShowsTotalResults,
    isLoadingMoreMovies,
    isLoadingMoreTvShows,
    moviesErrorMessage,
    tvShowsErrorMessage,
    bookmarkedKeys,
    inFlightKeys,
    errorMessage,
    errorNonce,
    paginationErrorMessage,
    paginationErrorNonce,
    feedbackType,
    feedbackNonce,
    scrollResetNonce,
  ];
}
