import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/features/home/domain/entities/movie.dart';
import 'package:popular_movies/features/home/domain/entities/movie_category.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import 'package:popular_movies/features/home/domain/entities/tv_show.dart';
import 'package:popular_movies/features/home/domain/repositories/home_repository.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_bloc.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_event.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_state.dart';

class MockHomeRepository extends Mock implements HomeRepository {}

void main() {
  late MockHomeRepository repository;

  const tAction = Genre(id: 28, name: 'Action');
  const tDrama = Genre(id: 18, name: 'Drama');

  const tMovie1 = Movie(
    id: 1,
    title: 'Dune',
    overview: 'Sci-fi epic',
    genreIds: [28],
    genres: [tAction],
    voteAverage: 8.2,
  );

  const tMovie2 = Movie(
    id: 2,
    title: 'Past Lives',
    overview: 'Drama film',
    genreIds: [18],
    genres: [tDrama],
    voteAverage: 7.9,
  );

  const tTvShow1 = TvShow(
    id: 10,
    name: 'Severance',
    overview: 'Thriller series',
    genreIds: [18],
    voteAverage: 8.7,
  );

  setUpAll(() {
    registerFallbackValue(tMovie1);
  });

  setUp(() {
    repository = MockHomeRepository();
    when(() => repository.getFavoriteMovieIds()).thenReturn(const {});
    when(
      () => repository.watchFavoritesChanges(),
    ).thenAnswer((_) => const Stream<void>.empty());
    when(() => repository.saveFavoriteMovieIds(any())).thenAnswer((_) async {});
    when(() => repository.saveFavoriteMovie(any())).thenAnswer((_) async {});
    when(() => repository.removeFavoriteMovie(any())).thenAnswer((_) async {});
  });

  blocTest<HomeBloc, HomeState>(
    'HomeStarted loads genres, popular movies, and popular TV shows',
    build: () {
      when(
        () => repository.getMovieGenres(),
      ).thenAnswer((_) async => const Result.success([tAction, tDrama]));
      when(
        () => repository.getMovies(category: MovieCategory.popular, page: 1),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult(
            items: [tMovie1, tMovie2],
            page: 1,
            totalPages: 3,
            totalResults: 60,
          ),
        ),
      );
      when(() => repository.getPopularTvShows(page: 1)).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult(
            items: [tTvShow1],
            page: 1,
            totalPages: 2,
            totalResults: 40,
          ),
        ),
      );
      return HomeBloc(repository);
    },
    act: (bloc) => bloc.add(const HomeStarted()),
    expect: () => [
      const HomeState(
        moviesStatus: HomeLoadStatus.loading,
        tvShowsStatus: HomeLoadStatus.loading,
      ),
      const HomeState(
        genres: [tAction, tDrama],
        moviesStatus: HomeLoadStatus.success,
        movies: [tMovie1, tMovie2],
        moviesPage: 1,
        hasMoreMovies: true,
        tvShowsStatus: HomeLoadStatus.success,
        tvShows: [tTvShow1],
        tvShowsPage: 1,
        hasMoreTvShows: true,
      ),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'HomeCategoryChanged fetches movies for the newly selected category',
    build: () {
      when(
        () => repository.getMovies(category: MovieCategory.topRated, page: 1),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult(
            items: [tMovie2],
            page: 1,
            totalPages: 1,
            totalResults: 1,
          ),
        ),
      );
      return HomeBloc(repository);
    },
    act: (bloc) => bloc.add(const HomeCategoryChanged(MovieCategory.topRated)),
    expect: () => [
      const HomeState(
        selectedCategory: MovieCategory.topRated,
        moviesStatus: HomeLoadStatus.loading,
      ),
      const HomeState(
        selectedCategory: MovieCategory.topRated,
        moviesStatus: HomeLoadStatus.success,
        movies: [tMovie2],
        moviesPage: 1,
        hasMoreMovies: false,
      ),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'HomeNextMoviesPageRequested appends page 2 movies without duplicates',
    build: () {
      when(
        () => repository.getMovies(category: MovieCategory.popular, page: 2),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult(
            items: [tMovie1, tMovie2],
            page: 2,
            totalPages: 2,
            totalResults: 2,
          ),
        ),
      );
      return HomeBloc(repository);
    },
    seed: () => const HomeState(
      moviesStatus: HomeLoadStatus.success,
      movies: [tMovie1],
      moviesPage: 1,
      hasMoreMovies: true,
    ),
    act: (bloc) => bloc.add(const HomeNextMoviesPageRequested()),
    expect: () => [
      const HomeState(
        moviesStatus: HomeLoadStatus.success,
        movies: [tMovie1],
        moviesPage: 1,
        hasMoreMovies: true,
        isLoadingMoreMovies: true,
      ),
      const HomeState(
        moviesStatus: HomeLoadStatus.success,
        movies: [tMovie1, tMovie2],
        moviesPage: 2,
        hasMoreMovies: false,
        isLoadingMoreMovies: false,
      ),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'HomeGenreSelected filters movies client-side and null resets to All',
    build: () => HomeBloc(repository),
    seed: () => const HomeState(
      moviesStatus: HomeLoadStatus.success,
      movies: [tMovie1, tMovie2],
      genres: [tAction, tDrama],
    ),
    act: (bloc) {
      bloc.add(const HomeGenreSelected(28));
      bloc.add(const HomeGenreSelected(null));
    },
    verify: (bloc) {
      expect(bloc.state.selectedGenreId, isNull);
      expect(bloc.state.filteredMovies, [tMovie1, tMovie2]);
    },
  );

  blocTest<HomeBloc, HomeState>(
    'HomeCategoryChanged emits failure state on repository error',
    build: () {
      when(
        () => repository.getMovies(category: MovieCategory.upcoming, page: 1),
      ).thenAnswer((_) async => const Result.error(NetworkFailure()));
      return HomeBloc(repository);
    },
    act: (bloc) => bloc.add(const HomeCategoryChanged(MovieCategory.upcoming)),
    expect: () => [
      const HomeState(
        selectedCategory: MovieCategory.upcoming,
        moviesStatus: HomeLoadStatus.loading,
      ),
      const HomeState(
        selectedCategory: MovieCategory.upcoming,
        moviesStatus: HomeLoadStatus.failure,
        moviesErrorMessage: 'No internet connection',
      ),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'HomeCategoryChanged ignores stale response from an earlier category switch',
    build: () {
      final slowTopRated = Completer<Result<PaginatedResult<Movie>>>();
      when(
        () => repository.getMovies(category: MovieCategory.topRated, page: 1),
      ).thenAnswer((_) => slowTopRated.future);
      when(
        () => repository.getMovies(category: MovieCategory.upcoming, page: 1),
      ).thenAnswer((_) async {
        // Complete the slower earlier request after upcoming resolves.
        Future<void>.microtask(
          () => slowTopRated.complete(
            const Result.success(
              PaginatedResult(
                items: [tMovie1],
                page: 1,
                totalPages: 1,
                totalResults: 1,
              ),
            ),
          ),
        );
        return const Result.success(
          PaginatedResult(
            items: [tMovie2],
            page: 1,
            totalPages: 1,
            totalResults: 1,
          ),
        );
      });
      return HomeBloc(repository);
    },
    act: (bloc) {
      bloc.add(const HomeCategoryChanged(MovieCategory.topRated));
      bloc.add(const HomeCategoryChanged(MovieCategory.upcoming));
    },
    expect: () => [
      const HomeState(
        selectedCategory: MovieCategory.topRated,
        moviesStatus: HomeLoadStatus.loading,
      ),
      const HomeState(
        selectedCategory: MovieCategory.upcoming,
        moviesStatus: HomeLoadStatus.loading,
      ),
      const HomeState(
        selectedCategory: MovieCategory.upcoming,
        moviesStatus: HomeLoadStatus.success,
        movies: [tMovie2],
        moviesPage: 1,
        hasMoreMovies: false,
      ),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'HomeFavoriteToggled updates state and persists favorite movie IDs',
    build: () => HomeBloc(repository),
    act: (bloc) {
      bloc.add(const HomeFavoriteToggled(1));
      bloc.add(const HomeFavoriteToggled(2));
      bloc.add(const HomeFavoriteToggled(1));
    },
    expect: () => [
      const HomeState(favoriteMovieIds: {1}),
      const HomeState(favoriteMovieIds: {1, 2}),
      const HomeState(favoriteMovieIds: {2}),
    ],
    verify: (_) {
      verify(() => repository.saveFavoriteMovieIds({1})).called(1);
      verify(() => repository.saveFavoriteMovieIds({1, 2})).called(1);
      verify(() => repository.removeFavoriteMovie(1)).called(1);
    },
  );

  blocTest<HomeBloc, HomeState>(
    'HomeNextMoviesPageRequested emits pagination error feedback on failure',
    build: () {
      when(
        () => repository.getMovies(category: MovieCategory.popular, page: 2),
      ).thenAnswer((_) async => const Result.error(NetworkFailure()));
      return HomeBloc(repository);
    },
    seed: () => const HomeState(
      moviesStatus: HomeLoadStatus.success,
      movies: [tMovie1],
      moviesPage: 1,
      hasMoreMovies: true,
    ),
    act: (bloc) => bloc.add(const HomeNextMoviesPageRequested()),
    expect: () => [
      const HomeState(
        moviesStatus: HomeLoadStatus.success,
        movies: [tMovie1],
        moviesPage: 1,
        hasMoreMovies: true,
        isLoadingMoreMovies: true,
      ),
      const HomeState(
        moviesStatus: HomeLoadStatus.success,
        movies: [tMovie1],
        moviesPage: 1,
        hasMoreMovies: true,
        isLoadingMoreMovies: false,
        paginationErrorMessage: 'No internet connection',
        paginationErrorNonce: 1,
      ),
    ],
  );
}
