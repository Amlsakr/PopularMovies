import 'package:equatable/equatable.dart';

import '../../domain/entities/movie_category.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

final class HomeCategoryChanged extends HomeEvent {
  const HomeCategoryChanged(this.category);

  final MovieCategory category;

  @override
  List<Object?> get props => [category];
}

final class HomeNextMoviesPageRequested extends HomeEvent {
  const HomeNextMoviesPageRequested();
}

final class HomeNextTvShowsPageRequested extends HomeEvent {
  const HomeNextTvShowsPageRequested();
}

final class HomeGenreSelected extends HomeEvent {
  const HomeGenreSelected(this.genreId);

  /// `null` represents "All" genres.
  final int? genreId;

  @override
  List<Object?> get props => [genreId];
}

final class HomeSearchQueryChanged extends HomeEvent {
  const HomeSearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class HomeFavoriteToggled extends HomeEvent {
  const HomeFavoriteToggled(this.movieId);

  final int movieId;

  @override
  List<Object?> get props => [movieId];
}

final class HomeRefreshed extends HomeEvent {
  const HomeRefreshed();
}

final class HomeFavoritesSynced extends HomeEvent {
  const HomeFavoritesSynced();
}
