import 'package:equatable/equatable.dart';

import '../../domain/entities/movie_details.dart';

enum MovieDetailsLoadStatus { initial, loading, success, failure }

class MovieDetailsState extends Equatable {
  const MovieDetailsState({
    this.movieId = 0,
    this.status = MovieDetailsLoadStatus.initial,
    this.details,
    this.isFavorite = false,
    this.isRefreshing = false,
    this.errorMessage,
    this.refreshErrorMessage,
    this.refreshErrorNonce = 0,
  });

  final int movieId;
  final MovieDetailsLoadStatus status;
  final MovieDetails? details;
  final bool isFavorite;
  final bool isRefreshing;
  final String? errorMessage;
  final String? refreshErrorMessage;
  final int refreshErrorNonce;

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
    return MovieDetailsState(
      movieId: movieId ?? this.movieId,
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

  @override
  List<Object?> get props => [
    movieId,
    status,
    details,
    isFavorite,
    isRefreshing,
    errorMessage,
    refreshErrorMessage,
    refreshErrorNonce,
  ];
}
