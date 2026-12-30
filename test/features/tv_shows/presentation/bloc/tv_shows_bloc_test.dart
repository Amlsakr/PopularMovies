import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/features/all_tv_shows/domain/entities/tv_show_category.dart';
import 'package:popular_movies/features/all_tv_shows/domain/repositories/tv_shows_repository.dart';
import 'package:popular_movies/features/all_tv_shows/presentation/bloc/tv_shows_bloc.dart';
import 'package:popular_movies/features/all_tv_shows/presentation/bloc/tv_shows_event.dart';
import 'package:popular_movies/features/all_tv_shows/presentation/bloc/tv_shows_state.dart';

class _MockTvShowsRepository extends Mock implements TvShowsRepository {}

void main() {
  late _MockTvShowsRepository repository;

  const tShow1 = TvShow(
    id: 1396,
    name: 'Breaking Bad',
    overview: 'Chemistry teacher.',
    genreIds: [18, 80],
    firstAirDate: '2008-01-20',
    originalLanguage: 'en',
    voteAverage: 8.9,
    voteCount: 11543,
  );

  const tShow2 = TvShow(
    id: 94605,
    name: 'Arcane',
    overview: 'Twin cities.',
    genreIds: [16, 18],
    firstAirDate: '2021-11-06',
    originalLanguage: 'en',
    voteAverage: 8.8,
    voteCount: 3002,
  );

  const tShow3 = TvShow(
    id: 100088,
    name: 'The Last of Us',
    overview: 'Post-apocalyptic journey.',
    genreIds: [18],
    firstAirDate: '2023-01-15',
    originalLanguage: 'en',
    voteAverage: 8.7,
    voteCount: 3281,
  );

  setUpAll(() {
    registerFallbackValue(tShow1);
  });

  setUp(() {
    repository = _MockTvShowsRepository();
    when(() => repository.getFavoriteTvShowIds()).thenReturn(const {});
    when(
      () => repository.watchFavoritesChanges(),
    ).thenAnswer((_) => const Stream<void>.empty());
    when(
      () => repository.saveFavoriteTvShowIds(any()),
    ).thenAnswer((_) async {});
    when(() => repository.saveFavoriteTvShow(any())).thenAnswer((_) async {});
    when(() => repository.removeFavoriteTvShow(any())).thenAnswer((_) async {});
  });

  blocTest<TvShowsBloc, TvShowsState>(
    'TvShowsStarted defaults to popular, loads favorites and page 1 shows',
    build: () {
      when(() => repository.getFavoriteTvShowIds()).thenReturn({1396});
      when(
        () => repository.getTvShows(category: TvShowCategory.popular, page: 1),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult<TvShow>(
            items: [tShow1, tShow2],
            page: 1,
            totalPages: 5,
            totalResults: 100,
          ),
        ),
      );
      return TvShowsBloc(repository);
    },
    act: (bloc) => bloc.add(const TvShowsStarted()),
    expect: () => [
      const TvShowsState(
        selectedCategory: TvShowCategory.popular,
        status: TvShowsStatus.loading,
        favoriteTvShowIds: {1396},
      ),
      const TvShowsState(
        selectedCategory: TvShowCategory.popular,
        status: TvShowsStatus.success,
        shows: [tShow1, tShow2],
        page: 1,
        totalResults: 100,
        hasMore: true,
        favoriteTvShowIds: {1396},
      ),
    ],
  );

  blocTest<TvShowsBloc, TvShowsState>(
    'TvShowsStarted failure emits failure state with message',
    build: () {
      when(
        () => repository.getTvShows(category: TvShowCategory.popular, page: 1),
      ).thenAnswer((_) async => const Result.error(NetworkFailure()));
      return TvShowsBloc(repository);
    },
    act: (bloc) => bloc.add(const TvShowsStarted()),
    expect: () => [
      const TvShowsState(
        selectedCategory: TvShowCategory.popular,
        status: TvShowsStatus.loading,
      ),
      TvShowsState(
        selectedCategory: TvShowCategory.popular,
        status: TvShowsStatus.failure,
        errorMessage: const NetworkFailure().message,
      ),
    ],
  );

  blocTest<TvShowsBloc, TvShowsState>(
    'TvShowsCategoryChanged switches category and increments scrollResetNonce',
    build: () {
      when(
        () => repository.getTvShows(category: TvShowCategory.topRated, page: 1),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult<TvShow>(
            items: [tShow1],
            page: 1,
            totalPages: 1,
            totalResults: 1,
          ),
        ),
      );
      return TvShowsBloc(repository);
    },
    seed: () => const TvShowsState(
      selectedCategory: TvShowCategory.popular,
      status: TvShowsStatus.success,
      shows: [tShow2],
    ),
    act: (bloc) =>
        bloc.add(const TvShowsCategoryChanged(TvShowCategory.topRated)),
    expect: () => [
      const TvShowsState(
        selectedCategory: TvShowCategory.topRated,
        status: TvShowsStatus.loading,
        scrollResetNonce: 1,
      ),
      const TvShowsState(
        selectedCategory: TvShowCategory.topRated,
        status: TvShowsStatus.success,
        shows: [tShow1],
        page: 1,
        totalResults: 1,
        hasMore: false,
        scrollResetNonce: 1,
      ),
    ],
  );

  test(
    'drops stale category response when newer category completes first',
    () async {
      final airingTodayCompleter = Completer<Result<PaginatedResult<TvShow>>>();
      final topRatedCompleter = Completer<Result<PaginatedResult<TvShow>>>();

      when(
        () => repository.getTvShows(
          category: TvShowCategory.airingToday,
          page: 1,
        ),
      ).thenAnswer((_) => airingTodayCompleter.future);
      when(
        () => repository.getTvShows(category: TvShowCategory.topRated, page: 1),
      ).thenAnswer((_) => topRatedCompleter.future);

      final bloc = TvShowsBloc(repository);
      addTearDown(bloc.close);

      bloc.add(const TvShowsCategoryChanged(TvShowCategory.airingToday));
      bloc.add(const TvShowsCategoryChanged(TvShowCategory.topRated));
      await Future<void>.delayed(Duration.zero);

      topRatedCompleter.complete(
        const Result.success(
          PaginatedResult<TvShow>(
            items: [tShow1],
            page: 1,
            totalPages: 1,
            totalResults: 1,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      airingTodayCompleter.complete(
        const Result.success(
          PaginatedResult<TvShow>(
            items: [tShow3],
            page: 1,
            totalPages: 1,
            totalResults: 1,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.selectedCategory, TvShowCategory.topRated);
      expect(bloc.state.status, TvShowsStatus.success);
      expect(bloc.state.shows, [tShow1]);
    },
  );

  blocTest<TvShowsBloc, TvShowsState>(
    'TvShowsNextPageRequested appends page 2 items with deduplication',
    build: () {
      when(
        () => repository.getTvShows(category: TvShowCategory.popular, page: 2),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult<TvShow>(
            items: [tShow2, tShow3],
            page: 2,
            totalPages: 2,
            totalResults: 3,
          ),
        ),
      );
      return TvShowsBloc(repository);
    },
    seed: () => const TvShowsState(
      selectedCategory: TvShowCategory.popular,
      status: TvShowsStatus.success,
      shows: [tShow1, tShow2],
      page: 1,
      totalResults: 3,
      hasMore: true,
    ),
    act: (bloc) => bloc.add(const TvShowsNextPageRequested()),
    expect: () => [
      const TvShowsState(
        selectedCategory: TvShowCategory.popular,
        status: TvShowsStatus.success,
        shows: [tShow1, tShow2],
        page: 1,
        totalResults: 3,
        hasMore: true,
        isLoadingMore: true,
      ),
      const TvShowsState(
        selectedCategory: TvShowCategory.popular,
        status: TvShowsStatus.success,
        shows: [tShow1, tShow2, tShow3],
        page: 2,
        totalResults: 3,
        hasMore: false,
        isLoadingMore: false,
      ),
    ],
  );

  blocTest<TvShowsBloc, TvShowsState>(
    'pagination error increments nonce and preserves existing shows',
    build: () {
      when(
        () => repository.getTvShows(category: TvShowCategory.popular, page: 2),
      ).thenAnswer((_) async => const Result.error(NetworkFailure()));
      return TvShowsBloc(repository);
    },
    seed: () => const TvShowsState(
      selectedCategory: TvShowCategory.popular,
      status: TvShowsStatus.success,
      shows: [tShow1],
      page: 1,
      totalResults: 20,
      hasMore: true,
    ),
    act: (bloc) => bloc.add(const TvShowsNextPageRequested()),
    expect: () => [
      const TvShowsState(
        selectedCategory: TvShowCategory.popular,
        status: TvShowsStatus.success,
        shows: [tShow1],
        page: 1,
        totalResults: 20,
        hasMore: true,
        isLoadingMore: true,
      ),
      TvShowsState(
        selectedCategory: TvShowCategory.popular,
        status: TvShowsStatus.success,
        shows: const [tShow1],
        page: 1,
        totalResults: 20,
        hasMore: true,
        isLoadingMore: false,
        paginationErrorMessage: const NetworkFailure().message,
        paginationErrorNonce: 1,
      ),
    ],
  );

  test(
    'drops stale pagination response when category changes mid-request',
    () async {
      final page2Completer = Completer<Result<PaginatedResult<TvShow>>>();

      when(
        () => repository.getTvShows(category: TvShowCategory.popular, page: 2),
      ).thenAnswer((_) => page2Completer.future);
      when(
        () => repository.getTvShows(category: TvShowCategory.onTheAir, page: 1),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult<TvShow>(
            items: [tShow3],
            page: 1,
            totalPages: 1,
            totalResults: 1,
          ),
        ),
      );

      final bloc = TvShowsBloc(repository);
      addTearDown(bloc.close);

      bloc.emit(
        const TvShowsState(
          selectedCategory: TvShowCategory.popular,
          status: TvShowsStatus.success,
          shows: [tShow1],
          page: 1,
          totalResults: 10,
          hasMore: true,
        ),
      );

      bloc.add(const TvShowsNextPageRequested());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TvShowsCategoryChanged(TvShowCategory.onTheAir));
      await Future<void>.delayed(Duration.zero);

      page2Completer.complete(
        const Result.success(
          PaginatedResult<TvShow>(
            items: [tShow2],
            page: 2,
            totalPages: 2,
            totalResults: 10,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.selectedCategory, TvShowCategory.onTheAir);
      expect(bloc.state.shows, [tShow3]);
      expect(bloc.state.isLoadingMore, isFalse);
    },
  );

  blocTest<TvShowsBloc, TvShowsState>(
    'TvShowsRefreshed reloads current category without resetting scroll',
    build: () {
      when(
        () => repository.getTvShows(category: TvShowCategory.onTheAir, page: 1),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult<TvShow>(
            items: [tShow2],
            page: 1,
            totalPages: 1,
            totalResults: 1,
          ),
        ),
      );
      return TvShowsBloc(repository);
    },
    seed: () => const TvShowsState(
      selectedCategory: TvShowCategory.onTheAir,
      status: TvShowsStatus.success,
      shows: [tShow1],
      scrollResetNonce: 2,
    ),
    act: (bloc) => bloc.add(const TvShowsRefreshed()),
    expect: () => [
      const TvShowsState(
        selectedCategory: TvShowCategory.onTheAir,
        status: TvShowsStatus.loading,
        scrollResetNonce: 2,
      ),
      const TvShowsState(
        selectedCategory: TvShowCategory.onTheAir,
        status: TvShowsStatus.success,
        shows: [tShow2],
        page: 1,
        totalResults: 1,
        hasMore: false,
        scrollResetNonce: 2,
      ),
    ],
  );

  blocTest<TvShowsBloc, TvShowsState>(
    'TvShowsFavoriteToggled optimistically updates and rolls back on failure',
    build: () {
      when(
        () => repository.saveFavoriteTvShowIds({1396}),
      ).thenThrow(Exception('disk error'));
      return TvShowsBloc(repository);
    },
    seed: () => const TvShowsState(status: TvShowsStatus.success),
    act: (bloc) => bloc.add(const TvShowsFavoriteToggled(1396)),
    expect: () => [
      const TvShowsState(
        status: TvShowsStatus.success,
        favoriteTvShowIds: {1396},
      ),
      const TvShowsState(
        status: TvShowsStatus.success,
        favoriteTvShowIds: {},
        paginationErrorMessage: 'An unexpected error occurred',
        paginationErrorNonce: 1,
      ),
    ],
  );

  blocTest<TvShowsBloc, TvShowsState>(
    'TvShowsFavoritesSynced reloads favorites from repository',
    build: () {
      when(() => repository.getFavoriteTvShowIds()).thenReturn({1396, 94605});
      return TvShowsBloc(repository);
    },
    seed: () => const TvShowsState(status: TvShowsStatus.success),
    act: (bloc) => bloc.add(const TvShowsFavoritesSynced()),
    expect: () => [
      const TvShowsState(
        status: TvShowsStatus.success,
        favoriteTvShowIds: {1396, 94605},
      ),
    ],
  );

  test(
    're-tapping active category while loading does not issue duplicate request',
    () async {
      final completer = Completer<Result<PaginatedResult<TvShow>>>();
      when(
        () => repository.getTvShows(category: TvShowCategory.popular, page: 1),
      ).thenAnswer((_) => completer.future);

      final bloc = TvShowsBloc(repository);
      addTearDown(bloc.close);

      bloc.add(const TvShowsStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TvShowsCategoryChanged(TvShowCategory.popular));
      await Future<void>.delayed(Duration.zero);

      verify(
        () => repository.getTvShows(category: TvShowCategory.popular, page: 1),
      ).called(1);

      completer.complete(
        const Result.success(
          PaginatedResult<TvShow>(
            items: [tShow1],
            page: 1,
            totalPages: 1,
            totalResults: 1,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
    },
  );

  test(
    'restores cached tab results on switch back and clears cache on refresh',
    () async {
      when(
        () => repository.getTvShows(category: TvShowCategory.popular, page: 1),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult<TvShow>(
            items: [tShow1],
            page: 1,
            totalPages: 2,
            totalResults: 10,
          ),
        ),
      );
      when(
        () => repository.getTvShows(category: TvShowCategory.topRated, page: 1),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult<TvShow>(
            items: [tShow2],
            page: 1,
            totalPages: 1,
            totalResults: 5,
          ),
        ),
      );

      final bloc = TvShowsBloc(repository);
      addTearDown(bloc.close);

      bloc.add(const TvShowsStarted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.shows, [tShow1]);

      bloc.add(const TvShowsCategoryChanged(TvShowCategory.topRated));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.shows, [tShow2]);

      bloc.add(const TvShowsCategoryChanged(TvShowCategory.popular));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.selectedCategory, TvShowCategory.popular);
      expect(bloc.state.shows, [tShow1]);
      expect(bloc.state.totalResults, 10);
      verify(
        () => repository.getTvShows(category: TvShowCategory.popular, page: 1),
      ).called(1);

      bloc.add(const TvShowsRefreshed());
      await Future<void>.delayed(Duration.zero);
      verify(
        () => repository.getTvShows(category: TvShowCategory.popular, page: 1),
      ).called(1);
    },
  );
}
