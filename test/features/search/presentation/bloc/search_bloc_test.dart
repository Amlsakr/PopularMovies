import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/features/search/domain/entities/search_media_type.dart';
import 'package:popular_movies/features/search/domain/entities/search_result_item.dart';
import 'package:popular_movies/features/search/domain/repositories/search_repository.dart';
import 'package:popular_movies/features/search/presentation/bloc/search_bloc.dart';
import 'package:popular_movies/features/search/presentation/bloc/search_event.dart';
import 'package:popular_movies/features/search/presentation/bloc/search_state.dart';

class MockSearchRepository extends Mock implements SearchRepository {}

void main() {
  late MockSearchRepository repository;

  const tAdventure = Genre(id: 12, name: 'Adventure');
  const tSciFi = Genre(id: 878, name: 'Sci-Fi');

  const tMovie1 = SearchResultItem(
    id: 11,
    mediaType: SearchMediaType.movie,
    title: 'Star Wars',
    overview: 'Princess Leia is captured by Imperial forces.',
    genreIds: [12, 878],
    genres: [tAdventure, tSciFi],
    releaseDate: '1977-05-25',
    releaseYear: '1977',
    voteAverage: 8.2,
    runtimeMinutes: 121,
  );

  const tMovie2 = SearchResultItem(
    id: 505,
    mediaType: SearchMediaType.movie,
    title: 'Ema',
    overview: 'A dancer navigates art and family.',
    releaseDate: '2019-09-26',
    releaseYear: '2019',
    voteAverage: 7.1,
  );

  const tTv1 = SearchResultItem(
    id: 83867,
    mediaType: SearchMediaType.tv,
    title: 'Andor',
    overview: 'Rebel spy Cassian Andor.',
    releaseDate: '2022-09-21',
    releaseYear: '2022',
    voteAverage: 8.3,
  );

  setUpAll(() {
    registerFallbackValue(tMovie1);
    registerFallbackValue(SearchMediaType.movie);
  });

  setUp(() {
    repository = MockSearchRepository();
    when(() => repository.getFavoriteIds(any())).thenReturn(const {});
    when(
      () => repository.watchFavoritesChanges(),
    ).thenAnswer((_) => const Stream<void>.empty());
    when(
      () => repository.saveFavoriteIds(any(), any()),
    ).thenAnswer((_) async {});
    when(() => repository.saveFavoriteItem(any())).thenAnswer((_) async {});
    when(
      () => repository.removeFavoriteItem(any(), any()),
    ).thenAnswer((_) async {});
    when(
      () => repository.hydrateCachedMetadata(any()),
    ).thenAnswer((invocation) => invocation.positionalArguments.first as List<SearchResultItem>);
  });

  blocTest<SearchBloc, SearchState>(
    'SearchStarted loads initial movie results and saved favorite IDs',
    build: () {
      when(
        () => repository.getFavoriteIds(SearchMediaType.movie),
      ).thenReturn(const {11});
      when(
        () => repository.getFavoriteIds(SearchMediaType.tv),
      ).thenReturn(const {83867});
      when(
        () => repository.searchMedia(
          query: '',
          mediaType: SearchMediaType.movie,
          year: null,
          page: 1,
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult(
            items: [tMovie1, tMovie2],
            page: 1,
            totalPages: 2,
            totalResults: 40,
          ),
        ),
      );
      return SearchBloc.withDebounce(repository);
    },
    act: (bloc) => bloc.add(const SearchStarted()),
    expect: () => [
      const SearchState(
        status: SearchStatus.loading,
        favoriteMovieIds: {11},
        favoriteTvShowIds: {83867},
      ),
      const SearchState(
        status: SearchStatus.success,
        results: [tMovie1, tMovie2],
        page: 1,
        totalResults: 40,
        hasMore: true,
        favoriteMovieIds: {11},
        favoriteTvShowIds: {83867},
      ),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'SearchStarted emits failure state on repository error',
    build: () {
      when(
        () => repository.searchMedia(
          query: '',
          mediaType: SearchMediaType.movie,
          year: null,
          page: 1,
        ),
      ).thenAnswer((_) async => const Result.error(NetworkFailure()));
      return SearchBloc.withDebounce(repository);
    },
    act: (bloc) => bloc.add(const SearchStarted()),
    expect: () => [
      const SearchState(status: SearchStatus.loading),
      const SearchState(
        status: SearchStatus.failure,
        errorMessage: 'No internet connection',
      ),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'SearchQueryChanged debounces rapid keystrokes and executes only latest query',
    build: () {
      when(
        () => repository.searchMedia(
          query: 'Star Wars',
          mediaType: SearchMediaType.movie,
          year: null,
          page: 1,
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult(
            items: [tMovie1],
            page: 1,
            totalPages: 1,
            totalResults: 1,
          ),
        ),
      );
      return SearchBloc.withDebounce(
        repository,
        debounceDuration: const Duration(milliseconds: 50),
      );
    },
    act: (bloc) async {
      bloc.add(const SearchQueryChanged('St'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const SearchQueryChanged('Star Wars'));
      await Future<void>.delayed(const Duration(milliseconds: 80));
    },
    expect: () => [
      const SearchState(query: 'St'),
      const SearchState(query: 'Star Wars'),
      const SearchState(
        query: 'Star Wars',
        status: SearchStatus.loading,
        scrollResetNonce: 1,
      ),
      const SearchState(
        query: 'Star Wars',
        status: SearchStatus.success,
        results: [tMovie1],
        page: 1,
        totalResults: 1,
        hasMore: false,
        scrollResetNonce: 1,
      ),
    ],
    verify: (_) {
      verifyNever(
        () => repository.searchMedia(
          query: 'St',
          mediaType: SearchMediaType.movie,
          year: null,
          page: 1,
        ),
      );
      verify(
        () => repository.searchMedia(
          query: 'Star Wars',
          mediaType: SearchMediaType.movie,
          year: null,
          page: 1,
        ),
      ).called(1);
    },
  );

  blocTest<SearchBloc, SearchState>(
    'SearchNextPageRequested appends page 2 results with deduplication',
    build: () {
      when(
        () => repository.searchMedia(
          query: 'Star',
          mediaType: SearchMediaType.movie,
          year: null,
          page: 2,
        ),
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
      return SearchBloc.withDebounce(repository);
    },
    seed: () => const SearchState(
      query: 'Star',
      status: SearchStatus.success,
      results: [tMovie1],
      page: 1,
      totalResults: 2,
      hasMore: true,
    ),
    act: (bloc) => bloc.add(const SearchNextPageRequested()),
    expect: () => [
      const SearchState(
        query: 'Star',
        status: SearchStatus.success,
        results: [tMovie1],
        page: 1,
        totalResults: 2,
        hasMore: true,
        isLoadingMore: true,
      ),
      const SearchState(
        query: 'Star',
        status: SearchStatus.success,
        results: [tMovie1, tMovie2],
        page: 2,
        totalResults: 2,
        hasMore: false,
        isLoadingMore: false,
      ),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'SearchNextPageRequested emits pagination error feedback with incrementing nonce',
    build: () {
      when(
        () => repository.searchMedia(
          query: 'Star',
          mediaType: SearchMediaType.movie,
          year: null,
          page: 2,
        ),
      ).thenAnswer((_) async => const Result.error(NetworkFailure()));
      return SearchBloc.withDebounce(repository);
    },
    seed: () => const SearchState(
      query: 'Star',
      status: SearchStatus.success,
      results: [tMovie1],
      page: 1,
      totalResults: 2,
      hasMore: true,
    ),
    act: (bloc) => bloc.add(const SearchNextPageRequested()),
    expect: () => [
      const SearchState(
        query: 'Star',
        status: SearchStatus.success,
        results: [tMovie1],
        page: 1,
        totalResults: 2,
        hasMore: true,
        isLoadingMore: true,
      ),
      const SearchState(
        query: 'Star',
        status: SearchStatus.success,
        results: [tMovie1],
        page: 1,
        totalResults: 2,
        hasMore: true,
        isLoadingMore: false,
        paginationErrorMessage: 'No internet connection',
        paginationErrorNonce: 1,
      ),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'ignores stale response when mediaType switches before earlier request completes',
    build: () {
      final slowMovies = Completer<Result<PaginatedResult<SearchResultItem>>>();
      when(
        () => repository.searchMedia(
          query: 'Andor',
          mediaType: SearchMediaType.movie,
          year: null,
          page: 1,
        ),
      ).thenAnswer((_) => slowMovies.future);
      when(
        () => repository.searchMedia(
          query: 'Andor',
          mediaType: SearchMediaType.tv,
          year: null,
          page: 1,
        ),
      ).thenAnswer((_) async {
        Future<void>.microtask(
          () => slowMovies.complete(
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
            items: [tTv1],
            page: 1,
            totalPages: 1,
            totalResults: 1,
          ),
        );
      });
      return SearchBloc.withDebounce(repository);
    },
    act: (bloc) {
      bloc.add(const SearchSubmitted('Andor'));
      bloc.add(const SearchMediaTypeChanged(SearchMediaType.tv));
    },
    expect: () => [
      const SearchState(
        query: 'Andor',
        selectedMediaType: SearchMediaType.movie,
        status: SearchStatus.loading,
        scrollResetNonce: 1,
      ),
      const SearchState(
        query: 'Andor',
        selectedMediaType: SearchMediaType.tv,
        status: SearchStatus.loading,
        scrollResetNonce: 2,
      ),
      const SearchState(
        query: 'Andor',
        selectedMediaType: SearchMediaType.tv,
        status: SearchStatus.success,
        results: [tTv1],
        page: 1,
        totalResults: 1,
        hasMore: false,
        scrollResetNonce: 2,
      ),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'SearchYearChanged and SearchFiltersReset update year/media/query and reload',
    build: () {
      when(
        () => repository.searchMedia(
          query: 'Star',
          mediaType: SearchMediaType.tv,
          year: 2022,
          page: 1,
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult(
            items: [tTv1],
            page: 1,
            totalPages: 1,
            totalResults: 1,
          ),
        ),
      );
      when(
        () => repository.searchMedia(
          query: '',
          mediaType: SearchMediaType.movie,
          year: null,
          page: 1,
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult(
            items: [tMovie1, tMovie2],
            page: 1,
            totalPages: 1,
            totalResults: 2,
          ),
        ),
      );
      return SearchBloc.withDebounce(repository);
    },
    seed: () => const SearchState(
      query: 'Star',
      selectedMediaType: SearchMediaType.tv,
      status: SearchStatus.success,
    ),
    act: (bloc) async {
      bloc.add(const SearchYearChanged(2022));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SearchFiltersReset());
    },
    expect: () => [
      const SearchState(
        query: 'Star',
        selectedMediaType: SearchMediaType.tv,
        selectedYear: 2022,
        status: SearchStatus.loading,
        scrollResetNonce: 1,
      ),
      const SearchState(
        query: 'Star',
        selectedMediaType: SearchMediaType.tv,
        selectedYear: 2022,
        status: SearchStatus.success,
        results: [tTv1],
        page: 1,
        totalResults: 1,
        scrollResetNonce: 1,
      ),
      const SearchState(
        query: '',
        selectedMediaType: SearchMediaType.movie,
        status: SearchStatus.loading,
        scrollResetNonce: 2,
        inputResetNonce: 1,
      ),
      const SearchState(
        query: '',
        selectedMediaType: SearchMediaType.movie,
        status: SearchStatus.success,
        results: [tMovie1, tMovie2],
        page: 1,
        totalResults: 2,
        scrollResetNonce: 2,
        inputResetNonce: 1,
      ),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'SearchFavoriteToggled optimistically updates and persists movie and TV favorites independently',
    build: () => SearchBloc.withDebounce(repository),
    act: (bloc) {
      bloc.add(const SearchFavoriteToggled(tMovie1));
      bloc.add(const SearchFavoriteToggled(tTv1));
      bloc.add(const SearchFavoriteToggled(tMovie1));
    },
    expect: () => [
      const SearchState(favoriteMovieIds: {11}),
      const SearchState(favoriteMovieIds: {11}, favoriteTvShowIds: {83867}),
      const SearchState(favoriteMovieIds: {}, favoriteTvShowIds: {83867}),
    ],
    verify: (_) {
      verify(() => repository.saveFavoriteItem(tMovie1)).called(1);
      verify(() => repository.saveFavoriteItem(tTv1)).called(1);
      verify(
        () => repository.removeFavoriteItem(SearchMediaType.movie, 11),
      ).called(1);
    },
  );

  blocTest<SearchBloc, SearchState>(
    'SearchFavoriteToggled rolls back optimistic state if saveFavoriteItem throws',
    build: () {
      when(
        () => repository.saveFavoriteItem(tMovie1),
      ).thenThrow(Exception('disk full'));
      return SearchBloc.withDebounce(repository);
    },
    act: (bloc) => bloc.add(const SearchFavoriteToggled(tMovie1)),
    expect: () => [
      const SearchState(favoriteMovieIds: {11}),
      const SearchState(
        favoriteMovieIds: {},
        paginationErrorMessage: 'An unexpected error occurred',
        paginationErrorNonce: 1,
      ),
    ],
  );
}
