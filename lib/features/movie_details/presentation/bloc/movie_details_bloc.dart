import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/presentation/details/media_details_loader_mixin.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';

import '../../domain/entities/movie_details.dart';
import '../../domain/repositories/movie_details_repository.dart';
import 'movie_details_event.dart';
import 'movie_details_state.dart';

@injectable
class MovieDetailsBloc extends Bloc<MovieDetailsEvent, MovieDetailsState>
    with
        MediaDetailsLoaderMixin<
          MovieDetailsEvent,
          MovieDetails,
          MovieDetailsState
        > {
  MovieDetailsBloc(this._repository) : super(const MovieDetailsState()) {
    on<MovieDetailsStarted>(
      (event, emit) => handleStarted(event.movieId, emit),
    );
    on<MovieDetailsRefreshed>((_, emit) => handleRefreshed(emit));
    on<MovieDetailsFavoriteToggled>(
      (_, emit) => handleFavoriteToggled(emit),
      transformer: MediaDetailsLoaderMixin.sequential(),
    );
  }

  final MovieDetailsRepository _repository;

  @override
  Future<Result<MovieDetails>> fetchDetails(
    int id, {
    required bool forceRefresh,
  }) => _repository.getMovieDetails(id, forceRefresh: forceRefresh);

  @override
  Set<int> readFavoriteIds() => _repository.getFavoriteMovieIds();

  @override
  Future<void> saveFavoriteIds(Set<int> ids) =>
      _repository.saveFavoriteMovieIds(ids);

  @override
  String get invalidIdErrorMessage => AppString.failedToLoadMovieDetails;
}
