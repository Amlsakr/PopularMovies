import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/features/movie_details/domain/entities/movie_details.dart';
import 'package:popular_movies/features/movie_details/domain/repositories/movie_details_repository.dart';
import 'package:popular_movies/features/movie_details/presentation/bloc/movie_details_bloc.dart';
import 'package:popular_movies/features/movie_details/presentation/bloc/movie_details_event.dart';
import 'package:popular_movies/features/movie_details/presentation/bloc/movie_details_state.dart';

class MockMovieDetailsRepository extends Mock
    implements MovieDetailsRepository {}

void main() {
  late MockMovieDetailsRepository repository;

  const tMovieId = 1595124;
  const tOtherMovieId = 42;

  const tDetails = MovieDetails(
    id: tMovieId,
    title: 'Steps',
    tagline: 'At midnight, we ride.',
    overview: 'A fairytale adventure.',
    releaseDate: '2026-11-20',
    runtime: 107,
    status: 'Released',
    voteAverage: 7.442,
    voteCount: 257,
    genres: [Genre(id: 16, name: 'Animation')],
  );

  const tUpdatedDetails = MovieDetails(
    id: tMovieId,
    title: 'Steps',
    tagline: 'At midnight, we ride.',
    overview: 'A fairytale adventure.',
    releaseDate: '2026-11-20',
    runtime: 107,
    status: 'Released',
    voteAverage: 7.8,
    voteCount: 310,
    genres: [Genre(id: 16, name: 'Animation')],
  );

  const tOtherDetails = MovieDetails(
    id: tOtherMovieId,
    title: 'Dune',
    overview: 'Desert planet epic.',
    voteAverage: 8.3,
    voteCount: 9000,
  );

  setUpAll(() {
    registerFallbackValue(tDetails);
  });

  setUp(() {
    repository = MockMovieDetailsRepository();
    when(() => repository.getFavoriteMovieIds()).thenReturn(const {});
    when(() => repository.saveFavoriteMovieIds(any())).thenAnswer((_) async {});
    when(() => repository.saveFavoriteMovie(any())).thenAnswer((_) async {});
    when(() => repository.removeFavoriteMovie(any())).thenAnswer((_) async {});
  });

  blocTest<MovieDetailsBloc, MovieDetailsState>(
    'MovieDetailsStarted with invalid movieId <= 0 fails immediately without calling repository',
    build: () => MovieDetailsBloc(repository),
    act: (bloc) => bloc.add(const MovieDetailsStarted(0)),
    expect: () => [
      const MovieDetailsState(
        movieId: 0,
        status: MovieDetailsLoadStatus.failure,
      ),
    ],
    verify: (_) {
      verifyNever(
        () => repository.getMovieDetails(
          any(),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      );
    },
  );

  blocTest<MovieDetailsBloc, MovieDetailsState>(
    'MovieDetailsStarted loads movie details and favorite status',
    build: () {
      when(() => repository.getFavoriteMovieIds()).thenReturn({tMovieId});
      when(
        () => repository.getMovieDetails(tMovieId, forceRefresh: false),
      ).thenAnswer((_) async => const Result.success(tDetails));
      return MovieDetailsBloc(repository);
    },
    act: (bloc) => bloc.add(const MovieDetailsStarted(tMovieId)),
    expect: () => [
      const MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.loading,
        isFavorite: true,
      ),
      const MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.success,
        details: tDetails,
        isFavorite: true,
      ),
    ],
  );

  blocTest<MovieDetailsBloc, MovieDetailsState>(
    'MovieDetailsStarted emits failure state on repository error',
    build: () {
      when(
        () => repository.getMovieDetails(tMovieId, forceRefresh: false),
      ).thenAnswer((_) async => const Result.error(NetworkFailure()));
      return MovieDetailsBloc(repository);
    },
    act: (bloc) => bloc.add(const MovieDetailsStarted(tMovieId)),
    expect: () => [
      const MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.loading,
      ),
      const MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.failure,
        errorMessage: 'No internet connection',
      ),
    ],
  );

  blocTest<MovieDetailsBloc, MovieDetailsState>(
    'MovieDetailsRefreshed from error state (details == null) shows loading and reloads',
    build: () {
      when(
        () => repository.getMovieDetails(tMovieId, forceRefresh: true),
      ).thenAnswer((_) async => const Result.success(tDetails));
      return MovieDetailsBloc(repository);
    },
    seed: () => const MovieDetailsState(
      movieId: tMovieId,
      status: MovieDetailsLoadStatus.failure,
      errorMessage: 'No internet connection',
    ),
    act: (bloc) => bloc.add(const MovieDetailsRefreshed()),
    expect: () => [
      const MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.loading,
      ),
      const MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.success,
        details: tDetails,
      ),
    ],
    verify: (_) {
      verify(
        () => repository.getMovieDetails(tMovieId, forceRefresh: true),
      ).called(1);
    },
  );

  blocTest<MovieDetailsBloc, MovieDetailsState>(
    'MovieDetailsRefreshed when details != null keeps content mounted via isRefreshing',
    build: () {
      when(
        () => repository.getMovieDetails(tMovieId, forceRefresh: true),
      ).thenAnswer((_) async => const Result.success(tUpdatedDetails));
      return MovieDetailsBloc(repository);
    },
    seed: () => const MovieDetailsState(
      movieId: tMovieId,
      status: MovieDetailsLoadStatus.success,
      details: tDetails,
    ),
    act: (bloc) => bloc.add(const MovieDetailsRefreshed()),
    expect: () => [
      const MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.success,
        details: tDetails,
        isRefreshing: true,
      ),
      const MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.success,
        details: tUpdatedDetails,
        isRefreshing: false,
      ),
    ],
  );

  blocTest<MovieDetailsBloc, MovieDetailsState>(
    'MovieDetailsRefreshed failure when details != null preserves details and increments refreshErrorNonce',
    build: () {
      when(
        () => repository.getMovieDetails(tMovieId, forceRefresh: true),
      ).thenAnswer((_) async => const Result.error(NetworkFailure()));
      return MovieDetailsBloc(repository);
    },
    seed: () => const MovieDetailsState(
      movieId: tMovieId,
      status: MovieDetailsLoadStatus.success,
      details: tDetails,
    ),
    act: (bloc) => bloc.add(const MovieDetailsRefreshed()),
    expect: () => [
      const MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.success,
        details: tDetails,
        isRefreshing: true,
      ),
      const MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.success,
        details: tDetails,
        isRefreshing: false,
        refreshErrorMessage: 'No internet connection',
        refreshErrorNonce: 1,
      ),
    ],
  );

  blocTest<MovieDetailsBloc, MovieDetailsState>(
    'MovieDetailsStarted ignores stale response from an earlier movie request',
    build: () {
      final slowFirst = Completer<Result<MovieDetails>>();
      when(
        () => repository.getMovieDetails(tMovieId, forceRefresh: false),
      ).thenAnswer((_) => slowFirst.future);
      when(
        () => repository.getMovieDetails(tOtherMovieId, forceRefresh: false),
      ).thenAnswer((_) async {
        Future<void>.microtask(
          () => slowFirst.complete(const Result.success(tDetails)),
        );
        return const Result.success(tOtherDetails);
      });
      return MovieDetailsBloc(repository);
    },
    act: (bloc) {
      bloc.add(const MovieDetailsStarted(tMovieId));
      bloc.add(const MovieDetailsStarted(tOtherMovieId));
    },
    expect: () => [
      const MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.loading,
      ),
      const MovieDetailsState(
        movieId: tOtherMovieId,
        status: MovieDetailsLoadStatus.loading,
      ),
      const MovieDetailsState(
        movieId: tOtherMovieId,
        status: MovieDetailsLoadStatus.success,
        details: tOtherDetails,
      ),
    ],
  );

  blocTest<MovieDetailsBloc, MovieDetailsState>(
    'MovieDetailsFavoriteToggled optimistically updates state and persists IDs',
    build: () {
      var persisted = <int>{10};
      when(() => repository.getFavoriteMovieIds()).thenAnswer((_) => persisted);
      when(() => repository.saveFavoriteMovieIds(any())).thenAnswer((
        invocation,
      ) async {
        persisted = Set<int>.from(
          invocation.positionalArguments.first as Set<int>,
        );
      });
      return MovieDetailsBloc(repository);
    },
    seed: () => const MovieDetailsState(
      movieId: tMovieId,
      status: MovieDetailsLoadStatus.success,
      details: tDetails,
      isFavorite: false,
    ),
    act: (bloc) async {
      bloc.add(const MovieDetailsFavoriteToggled());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const MovieDetailsFavoriteToggled());
    },
    expect: () => [
      const MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.success,
        details: tDetails,
        isFavorite: true,
      ),
      const MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.success,
        details: tDetails,
        isFavorite: false,
      ),
    ],
    verify: (_) {
      verify(() => repository.saveFavoriteMovie(tDetails)).called(1);
      verify(() => repository.removeFavoriteMovie(tMovieId)).called(1);
    },
  );
}
