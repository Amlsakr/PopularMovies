import 'package:popular_movies/core/presentation/details/media_details_state.dart';

import '../../domain/entities/movie_details.dart';

typedef MovieDetailsLoadStatus = MediaDetailsLoadStatus;

class MovieDetailsState
    extends MediaDetailsState<MovieDetails, MovieDetailsState> {
  const MovieDetailsState({
    int movieId = 0,
    super.status,
    super.details,
    super.isFavorite,
    super.isRefreshing,
    super.errorMessage,
    super.refreshErrorMessage,
    super.refreshErrorNonce,
  }) : super(mediaId: movieId);

  int get movieId => mediaId;

  MovieDetailsState copyWith({
    int? movieId,
    MovieDetailsLoadStatus? status,
    MovieDetails? details,
    bool? isFavorite,
    bool? isRefreshing,
    String? errorMessage,
    String? refreshErrorMessage,
    int? refreshErrorNonce,
    bool clearError = false,
    bool clearRefreshError = false,
    bool clearDetails = false,
  }) {
    return copyWithCore(
      mediaId: movieId,
      status: status,
      details: details,
      isFavorite: isFavorite,
      isRefreshing: isRefreshing,
      errorMessage: errorMessage,
      refreshErrorMessage: refreshErrorMessage,
      refreshErrorNonce: refreshErrorNonce,
      clearError: clearError,
      clearRefreshError: clearRefreshError,
      clearDetails: clearDetails,
    );
  }

  @override
  MovieDetailsState copyWithCore({
    int? mediaId,
    MediaDetailsLoadStatus? status,
    MovieDetails? details,
    bool? isFavorite,
    bool? isRefreshing,
    String? errorMessage,
    String? refreshErrorMessage,
    int? refreshErrorNonce,
    bool clearError = false,
    bool clearRefreshError = false,
    bool clearDetails = false,
  }) {
    return MovieDetailsState(
      movieId: mediaId ?? this.mediaId,
      status: status ?? this.status,
      details: clearDetails ? null : (details ?? this.details),
      isFavorite: isFavorite ?? this.isFavorite,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      refreshErrorMessage: clearRefreshError
          ? null
          : (refreshErrorMessage ?? this.refreshErrorMessage),
      refreshErrorNonce: refreshErrorNonce ?? this.refreshErrorNonce,
    );
  }
}
