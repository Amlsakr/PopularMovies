import 'package:equatable/equatable.dart';

sealed class MovieDetailsEvent extends Equatable {
  const MovieDetailsEvent();

  @override
  List<Object?> get props => [];
}

final class MovieDetailsStarted extends MovieDetailsEvent {
  const MovieDetailsStarted(this.movieId);

  final int movieId;

  @override
  List<Object?> get props => [movieId];
}

final class MovieDetailsRefreshed extends MovieDetailsEvent {
  const MovieDetailsRefreshed();
}

final class MovieDetailsFavoriteToggled extends MovieDetailsEvent {
  const MovieDetailsFavoriteToggled();
}
