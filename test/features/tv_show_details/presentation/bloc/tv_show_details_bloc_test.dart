import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/features/tv_show_details/domain/entities/tv_show_details.dart';
import 'package:popular_movies/features/tv_show_details/domain/repositories/tv_show_details_repository.dart';
import 'package:popular_movies/features/tv_show_details/presentation/bloc/tv_show_details_bloc.dart';
import 'package:popular_movies/features/tv_show_details/presentation/bloc/tv_show_details_event.dart';
import 'package:popular_movies/features/tv_show_details/presentation/bloc/tv_show_details_state.dart';

class MockTvShowDetailsRepository extends Mock
    implements TvShowDetailsRepository {}

void main() {
  late MockTvShowDetailsRepository repository;

  const tTvId = 202250;
  const tOtherTvId = 1399;

  const tDetails = TvShowDetails(
    id: tTvId,
    name: 'Dirty Linen',
    overview: 'A young woman infiltrates an influential household.',
    firstAirDate: '2023-01-23',
    lastAirDate: '2023-08-25',
    episodeRunTime: [30],
    numberOfSeasons: 2,
    numberOfEpisodes: 153,
    status: 'Ended',
    type: 'Scripted',
    voteAverage: 6.6,
    voteCount: 107,
    genres: [Genre(id: 18, name: 'Drama')],
  );

  const tUpdatedDetails = TvShowDetails(
    id: tTvId,
    name: 'Dirty Linen',
    overview: 'A young woman infiltrates an influential household.',
    firstAirDate: '2023-01-23',
    lastAirDate: '2023-08-25',
    episodeRunTime: [30],
    numberOfSeasons: 2,
    numberOfEpisodes: 153,
    status: 'Ended',
    type: 'Scripted',
    voteAverage: 7.1,
    voteCount: 140,
    genres: [Genre(id: 18, name: 'Drama')],
  );

  const tOtherDetails = TvShowDetails(
    id: tOtherTvId,
    name: 'Game of Thrones',
    overview: 'Nine noble families fight for control over Westeros.',
    voteAverage: 8.4,
    voteCount: 22000,
  );

  setUpAll(() {
    registerFallbackValue(tDetails);
  });

  setUp(() {
    repository = MockTvShowDetailsRepository();
    when(() => repository.getFavoriteTvShowIds()).thenReturn(const {});
    when(
      () => repository.saveFavoriteTvShowIds(any()),
    ).thenAnswer((_) async {});
    when(() => repository.saveFavoriteTvShow(any())).thenAnswer((_) async {});
    when(() => repository.removeFavoriteTvShow(any())).thenAnswer((_) async {});
    when(() => repository.getWatchlistTvShowIds()).thenReturn(const {});
    when(
      () => repository.saveWatchlistTvShowIds(any()),
    ).thenAnswer((_) async {});
  });

  blocTest<TvShowDetailsBloc, TvShowDetailsState>(
    'TvShowDetailsStarted with invalid tvId <= 0 fails immediately without calling repository',
    build: () => TvShowDetailsBloc(repository),
    act: (bloc) => bloc.add(const TvShowDetailsStarted(0)),
    expect: () => [
      const TvShowDetailsState(
        tvId: 0,
        status: TvShowDetailsLoadStatus.failure,
      ),
    ],
    verify: (_) {
      verifyNever(
        () => repository.getTvShowDetails(
          any(),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      );
    },
  );

  blocTest<TvShowDetailsBloc, TvShowDetailsState>(
    'TvShowDetailsStarted loads details along with favorite and watchlist status',
    build: () {
      when(() => repository.getFavoriteTvShowIds()).thenReturn({tTvId});
      when(() => repository.getWatchlistTvShowIds()).thenReturn({tTvId});
      when(
        () => repository.getTvShowDetails(tTvId, forceRefresh: false),
      ).thenAnswer((_) async => const Result.success(tDetails));
      return TvShowDetailsBloc(repository);
    },
    act: (bloc) => bloc.add(const TvShowDetailsStarted(tTvId)),
    expect: () => [
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.loading,
        isFavorite: true,
        isInWatchlist: true,
      ),
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tDetails,
        isFavorite: true,
        isInWatchlist: true,
      ),
    ],
  );

  blocTest<TvShowDetailsBloc, TvShowDetailsState>(
    'TvShowDetailsStarted emits failure state on repository error',
    build: () {
      when(
        () => repository.getTvShowDetails(tTvId, forceRefresh: false),
      ).thenAnswer((_) async => const Result.error(NetworkFailure()));
      return TvShowDetailsBloc(repository);
    },
    act: (bloc) => bloc.add(const TvShowDetailsStarted(tTvId)),
    expect: () => [
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.loading,
      ),
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.failure,
        errorMessage: 'No internet connection',
      ),
    ],
  );

  blocTest<TvShowDetailsBloc, TvShowDetailsState>(
    'TvShowDetailsRefreshed from error state (details == null) shows loading and reloads',
    build: () {
      when(
        () => repository.getTvShowDetails(tTvId, forceRefresh: true),
      ).thenAnswer((_) async => const Result.success(tDetails));
      return TvShowDetailsBloc(repository);
    },
    seed: () => const TvShowDetailsState(
      tvId: tTvId,
      status: TvShowDetailsLoadStatus.failure,
      errorMessage: 'No internet connection',
    ),
    act: (bloc) => bloc.add(const TvShowDetailsRefreshed()),
    expect: () => [
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.loading,
      ),
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tDetails,
      ),
    ],
    verify: (_) {
      verify(
        () => repository.getTvShowDetails(tTvId, forceRefresh: true),
      ).called(1);
    },
  );

  blocTest<TvShowDetailsBloc, TvShowDetailsState>(
    'TvShowDetailsRefreshed when details != null keeps content mounted via isRefreshing',
    build: () {
      when(
        () => repository.getTvShowDetails(tTvId, forceRefresh: true),
      ).thenAnswer((_) async => const Result.success(tUpdatedDetails));
      return TvShowDetailsBloc(repository);
    },
    seed: () => const TvShowDetailsState(
      tvId: tTvId,
      status: TvShowDetailsLoadStatus.success,
      details: tDetails,
    ),
    act: (bloc) => bloc.add(const TvShowDetailsRefreshed()),
    expect: () => [
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tDetails,
        isRefreshing: true,
      ),
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tUpdatedDetails,
        isRefreshing: false,
      ),
    ],
  );

  blocTest<TvShowDetailsBloc, TvShowDetailsState>(
    'TvShowDetailsRefreshed failure preserves details and increments refreshErrorNonce',
    build: () {
      when(
        () => repository.getTvShowDetails(tTvId, forceRefresh: true),
      ).thenAnswer((_) async => const Result.error(NetworkFailure()));
      return TvShowDetailsBloc(repository);
    },
    seed: () => const TvShowDetailsState(
      tvId: tTvId,
      status: TvShowDetailsLoadStatus.success,
      details: tDetails,
    ),
    act: (bloc) => bloc.add(const TvShowDetailsRefreshed()),
    expect: () => [
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tDetails,
        isRefreshing: true,
      ),
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tDetails,
        isRefreshing: false,
        refreshErrorMessage: 'No internet connection',
        refreshErrorNonce: 1,
      ),
    ],
  );

  blocTest<TvShowDetailsBloc, TvShowDetailsState>(
    'TvShowDetailsStarted ignores stale response from an earlier TV show request',
    build: () {
      final slowFirst = Completer<Result<TvShowDetails>>();
      when(
        () => repository.getTvShowDetails(tTvId, forceRefresh: false),
      ).thenAnswer((_) => slowFirst.future);
      when(
        () => repository.getTvShowDetails(tOtherTvId, forceRefresh: false),
      ).thenAnswer((_) async {
        Future<void>.microtask(
          () => slowFirst.complete(const Result.success(tDetails)),
        );
        return const Result.success(tOtherDetails);
      });
      return TvShowDetailsBloc(repository);
    },
    act: (bloc) {
      bloc.add(const TvShowDetailsStarted(tTvId));
      bloc.add(const TvShowDetailsStarted(tOtherTvId));
    },
    expect: () => [
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.loading,
      ),
      const TvShowDetailsState(
        tvId: tOtherTvId,
        status: TvShowDetailsLoadStatus.loading,
      ),
      const TvShowDetailsState(
        tvId: tOtherTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tOtherDetails,
      ),
    ],
  );

  blocTest<TvShowDetailsBloc, TvShowDetailsState>(
    'TvShowDetailsFavoriteToggled and TvShowDetailsWatchlistToggled optimistically update and persist',
    build: () {
      var persistedFavs = <int>{10};
      var persistedWatchlist = <int>{20};
      when(
        () => repository.getFavoriteTvShowIds(),
      ).thenAnswer((_) => persistedFavs);
      when(() => repository.saveFavoriteTvShowIds(any())).thenAnswer((
        invocation,
      ) async {
        persistedFavs = Set<int>.from(
          invocation.positionalArguments.first as Set<int>,
        );
      });
      when(
        () => repository.getWatchlistTvShowIds(),
      ).thenAnswer((_) => persistedWatchlist);
      when(() => repository.saveWatchlistTvShowIds(any())).thenAnswer((
        invocation,
      ) async {
        persistedWatchlist = Set<int>.from(
          invocation.positionalArguments.first as Set<int>,
        );
      });
      return TvShowDetailsBloc(repository);
    },
    seed: () => const TvShowDetailsState(
      tvId: tTvId,
      status: TvShowDetailsLoadStatus.success,
      details: tDetails,
    ),
    act: (bloc) async {
      bloc.add(const TvShowDetailsFavoriteToggled());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TvShowDetailsWatchlistToggled());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TvShowDetailsWatchlistToggled());
    },
    expect: () => [
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tDetails,
        isFavorite: true,
      ),
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tDetails,
        isFavorite: true,
        isInWatchlist: true,
      ),
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tDetails,
        isFavorite: true,
        isInWatchlist: false,
      ),
    ],
    verify: (_) {
      verify(() => repository.saveFavoriteTvShow(tDetails)).called(1);
      verify(() => repository.saveWatchlistTvShowIds({20, tTvId})).called(1);
      verify(() => repository.saveWatchlistTvShowIds({20})).called(1);
    },
  );

  blocTest<TvShowDetailsBloc, TvShowDetailsState>(
    'TvShowDetailsWatchlistToggled rolls back state when persistence throws',
    build: () {
      when(
        () => repository.saveWatchlistTvShowIds(any()),
      ).thenThrow(Exception('storage error'));
      return TvShowDetailsBloc(repository);
    },
    seed: () => const TvShowDetailsState(
      tvId: tTvId,
      status: TvShowDetailsLoadStatus.success,
      details: tDetails,
      isInWatchlist: false,
    ),
    act: (bloc) => bloc.add(const TvShowDetailsWatchlistToggled()),
    expect: () => [
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tDetails,
        isInWatchlist: true,
      ),
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tDetails,
        isInWatchlist: false,
      ),
    ],
  );

  blocTest<TvShowDetailsBloc, TvShowDetailsState>(
    'TvShowDetailsRefreshed re-syncs favorite and watchlist flags on success',
    build: () {
      when(() => repository.getFavoriteTvShowIds()).thenReturn({tTvId});
      when(() => repository.getWatchlistTvShowIds()).thenReturn({tTvId});
      when(
        () => repository.getTvShowDetails(tTvId, forceRefresh: true),
      ).thenAnswer((_) async => const Result.success(tUpdatedDetails));
      return TvShowDetailsBloc(repository);
    },
    seed: () => const TvShowDetailsState(
      tvId: tTvId,
      status: TvShowDetailsLoadStatus.success,
      details: tDetails,
      isFavorite: false,
      isInWatchlist: false,
    ),
    act: (bloc) => bloc.add(const TvShowDetailsRefreshed()),
    expect: () => [
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tDetails,
        isRefreshing: true,
        isFavorite: false,
        isInWatchlist: false,
      ),
      const TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tUpdatedDetails,
        isRefreshing: false,
        isFavorite: true,
        isInWatchlist: true,
      ),
    ],
  );
}
