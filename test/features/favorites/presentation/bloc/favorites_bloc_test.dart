import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/features/favorites/domain/entities/favorite_media.dart';
import 'package:popular_movies/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_event.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_state.dart';

class _MockFavoritesRepository extends Mock implements FavoritesRepository {}

void main() {
  late _MockFavoritesRepository repository;
  late StreamController<void> watchController;

  final tMovie = FavoriteMedia(
    id: 11,
    mediaType: MediaType.movie,
    title: 'Star Wars',
    overview: 'Space opera',
    runtimeMinutes: 121,
    savedAt: DateTime.fromMillisecondsSinceEpoch(1000),
    languageCode: 'en',
  );

  final tTvShow = FavoriteMedia(
    id: 200,
    mediaType: MediaType.tv,
    title: 'Severance',
    overview: 'Thriller series',
    seasonsCount: 2,
    savedAt: DateTime.fromMillisecondsSinceEpoch(2000),
    languageCode: 'en',
  );

  setUpAll(() {
    registerFallbackValue(tMovie);
    registerFallbackValue(MediaType.movie);
  });

  setUp(() {
    repository = _MockFavoritesRepository();
    watchController = StreamController<void>.broadcast();

    when(() => repository.watchFavorites())
        .thenAnswer((_) => watchController.stream);
    when(() => repository.getFavorites(mediaType: MediaType.movie))
        .thenReturn([tMovie]);
    when(() => repository.getFavorites(mediaType: MediaType.tv))
        .thenReturn([tTvShow]);
    when(
      () => repository.hydrateFavorites(
        MediaType.movie,
        forceRefresh: any(named: 'forceRefresh'),
      ),
    ).thenAnswer((_) async => [tMovie]);
    when(
      () => repository.hydrateFavorites(
        MediaType.tv,
        forceRefresh: any(named: 'forceRefresh'),
      ),
    ).thenAnswer((_) async => [tTvShow]);
    when(
      () => repository.removeFavorite(
        mediaType: any(named: 'mediaType'),
        id: any(named: 'id'),
      ),
    ).thenAnswer((_) async {});
    when(() => repository.saveFavorite(any())).thenAnswer((_) async {});
    when(() => repository.getPendingGuestFavoritesToMerge())
        .thenReturn(const []);
    when(() => repository.mergeGuestFavorites()).thenAnswer((_) async {});
    when(() => repository.discardGuestFavorites()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await watchController.close();
  });

  blocTest<FavoritesBloc, FavoritesState>(
    'FavoritesStarted loads movies and TV shows and hydrates active tab',
    build: () => FavoritesBloc(repository),
    act: (bloc) => bloc.add(const FavoritesStarted()),
    expect: () => [
      FavoritesState(
        status: FavoritesStatus.success,
        selectedMediaType: MediaType.movie,
        movies: [tMovie],
        tvShows: [tTvShow],
      ),
      FavoritesState(
        status: FavoritesStatus.success,
        selectedMediaType: MediaType.movie,
        movies: [tMovie],
        tvShows: [tTvShow],
        isHydrating: true,
      ),
      FavoritesState(
        status: FavoritesStatus.success,
        selectedMediaType: MediaType.movie,
        movies: [tMovie],
        tvShows: [tTvShow],
        isHydrating: false,
      ),
    ],
  );

  blocTest<FavoritesBloc, FavoritesState>(
    'FavoritesMediaTypeChanged switches tab, increments scrollResetNonce, and hydrates TV tab',
    build: () => FavoritesBloc(repository),
    seed: () => FavoritesState(
      status: FavoritesStatus.success,
      movies: [tMovie],
      tvShows: [tTvShow],
    ),
    act: (bloc) => bloc.add(const FavoritesMediaTypeChanged(MediaType.tv)),
    expect: () => [
      FavoritesState(
        status: FavoritesStatus.success,
        selectedMediaType: MediaType.tv,
        movies: [tMovie],
        tvShows: [tTvShow],
        scrollResetNonce: 1,
      ),
      FavoritesState(
        status: FavoritesStatus.success,
        selectedMediaType: MediaType.tv,
        movies: [tMovie],
        tvShows: [tTvShow],
        scrollResetNonce: 1,
        isHydrating: true,
      ),
      FavoritesState(
        status: FavoritesStatus.success,
        selectedMediaType: MediaType.tv,
        movies: [tMovie],
        tvShows: [tTvShow],
        scrollResetNonce: 1,
        isHydrating: false,
      ),
    ],
  );

  blocTest<FavoritesBloc, FavoritesState>(
    'FavoritesItemRemoved removes optimistically and records lastRemovedItem',
    build: () => FavoritesBloc(repository),
    seed: () => FavoritesState(
      status: FavoritesStatus.success,
      movies: [tMovie],
      tvShows: [tTvShow],
    ),
    act: (bloc) => bloc.add(FavoritesItemRemoved(tMovie)),
    expect: () => [
      FavoritesState(
        status: FavoritesStatus.success,
        movies: const [],
        tvShows: [tTvShow],
      ),
      FavoritesState(
        status: FavoritesStatus.success,
        movies: const [],
        tvShows: [tTvShow],
        lastRemovedItem: tMovie,
        removedNonce: 1,
      ),
    ],
    verify: (_) {
      verify(
        () => repository.removeFavorite(mediaType: MediaType.movie, id: 11),
      ).called(1);
    },
  );

  blocTest<FavoritesBloc, FavoritesState>(
    'FavoritesItemRemoved rolls back when repository throws',
    build: () {
      when(
        () => repository.removeFavorite(
          mediaType: MediaType.movie,
          id: 11,
        ),
      ).thenThrow(Exception('disk error'));
      return FavoritesBloc(repository);
    },
    seed: () => FavoritesState(
      status: FavoritesStatus.success,
      movies: [tMovie],
      tvShows: [tTvShow],
    ),
    act: (bloc) => bloc.add(FavoritesItemRemoved(tMovie)),
    expect: () => [
      FavoritesState(
        status: FavoritesStatus.success,
        movies: const [],
        tvShows: [tTvShow],
      ),
      FavoritesState(
        status: FavoritesStatus.success,
        movies: [tMovie],
        tvShows: [tTvShow],
        errorMessage: AppString.failedToLoadFavorites,
        errorNonce: 1,
      ),
    ],
  );

  blocTest<FavoritesBloc, FavoritesState>(
    'FavoritesItemRestored saves item back and reloads state',
    build: () => FavoritesBloc(repository),
    seed: () => FavoritesState(
      status: FavoritesStatus.success,
      movies: const [],
      tvShows: [tTvShow],
    ),
    act: (bloc) => bloc.add(FavoritesItemRestored(tMovie)),
    expect: () => [
      FavoritesState(
        status: FavoritesStatus.success,
        movies: [tMovie],
        tvShows: [tTvShow],
      ),
    ],
    verify: (_) {
      verify(() => repository.saveFavorite(tMovie)).called(1);
    },
  );

  blocTest<FavoritesBloc, FavoritesState>(
    'ignores stale hydration results when tab changes mid-flight',
    build: () {
      final staleCompleter = Completer<List<FavoriteMedia>>();
      when(
        () => repository.hydrateFavorites(MediaType.movie),
      ).thenAnswer((_) => staleCompleter.future);
      when(
        () => repository.hydrateFavorites(MediaType.tv),
      ).thenAnswer((_) async => [tTvShow]);
      Future<void>.delayed(const Duration(milliseconds: 20)).then(
        (_) => staleCompleter.complete(const []),
      );
      return FavoritesBloc(repository);
    },
    act: (bloc) async {
      bloc.add(const FavoritesStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const FavoritesMediaTypeChanged(MediaType.tv));
      await Future<void>.delayed(const Duration(milliseconds: 40));
    },
    verify: (bloc) {
      expect(bloc.state.selectedMediaType, MediaType.tv);
      expect(bloc.state.movies, [tMovie]);
      expect(bloc.state.tvShows, [tTvShow]);
    },
  );

  blocTest<FavoritesBloc, FavoritesState>(
    'FavoritesStarted emits pendingGuestMergeCount when guest favorites exist',
    build: () {
      when(() => repository.getPendingGuestFavoritesToMerge())
          .thenReturn([tMovie]);
      return FavoritesBloc(repository);
    },
    act: (bloc) => bloc.add(const FavoritesStarted()),
    verify: (bloc) {
      expect(bloc.state.pendingGuestMergeCount, 1);
    },
  );

  blocTest<FavoritesBloc, FavoritesState>(
    'FavoritesGuestMergeAccepted merges guest favorites and resets count',
    build: () => FavoritesBloc(repository),
    seed: () => FavoritesState(
      status: FavoritesStatus.success,
      movies: [tMovie],
      pendingGuestMergeCount: 2,
    ),
    act: (bloc) => bloc.add(const FavoritesGuestMergeAccepted()),
    verify: (bloc) {
      expect(bloc.state.pendingGuestMergeCount, 0);
      verify(() => repository.mergeGuestFavorites()).called(1);
    },
  );

  blocTest<FavoritesBloc, FavoritesState>(
    'FavoritesGuestMergeDiscarded discards guest favorites and resets count',
    build: () => FavoritesBloc(repository),
    seed: () => FavoritesState(
      status: FavoritesStatus.success,
      movies: [tMovie],
      pendingGuestMergeCount: 2,
    ),
    act: (bloc) => bloc.add(const FavoritesGuestMergeDiscarded()),
    verify: (bloc) {
      expect(bloc.state.pendingGuestMergeCount, 0);
      verify(() => repository.discardGuestFavorites()).called(1);
    },
  );
}
