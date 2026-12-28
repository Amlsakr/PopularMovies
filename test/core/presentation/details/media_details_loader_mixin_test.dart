import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/presentation/details/media_details_loader_mixin.dart';
import 'package:popular_movies/core/presentation/details/media_details_state.dart';

sealed class _FakeEvent {
  const _FakeEvent();
}

final class _Started extends _FakeEvent {
  const _Started(this.id);
  final int id;
}

final class _Refreshed extends _FakeEvent {
  const _Refreshed();
}

final class _FavoriteToggled extends _FakeEvent {
  const _FavoriteToggled();
}

class _FakeDetailsState extends MediaDetailsState<String, _FakeDetailsState> {
  const _FakeDetailsState({
    super.mediaId,
    super.status,
    super.details,
    super.isFavorite,
    super.isRefreshing,
    super.errorMessage,
    super.refreshErrorMessage,
    super.refreshErrorNonce,
  });

  @override
  _FakeDetailsState copyWithCore({
    int? mediaId,
    MediaDetailsLoadStatus? status,
    String? details,
    bool? isFavorite,
    bool? isRefreshing,
    String? errorMessage,
    String? refreshErrorMessage,
    int? refreshErrorNonce,
    bool clearError = false,
    bool clearRefreshError = false,
    bool clearDetails = false,
  }) {
    return _FakeDetailsState(
      mediaId: mediaId ?? this.mediaId,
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
}

class _FakeDetailsBloc extends Bloc<_FakeEvent, _FakeDetailsState>
    with MediaDetailsLoaderMixin<_FakeEvent, String, _FakeDetailsState> {
  _FakeDetailsBloc({
    required this.onFetch,
    Set<int> initialFavorites = const {},
  }) : persistedFavorites = Set<int>.from(initialFavorites),
       super(const _FakeDetailsState()) {
    on<_Started>((event, emit) => handleStarted(event.id, emit));
    on<_Refreshed>((_, emit) => handleRefreshed(emit));
    on<_FavoriteToggled>(
      (_, emit) => handleFavoriteToggled(emit),
      transformer: MediaDetailsLoaderMixin.sequential(),
    );
  }

  final Future<Result<String>> Function(int id, {required bool forceRefresh})
  onFetch;
  Set<int> persistedFavorites;
  final List<Set<int>> savedSnapshots = [];

  @override
  Future<Result<String>> fetchDetails(int id, {required bool forceRefresh}) =>
      onFetch(id, forceRefresh: forceRefresh);

  @override
  Set<int> readFavoriteIds() => persistedFavorites;

  @override
  Future<void> saveFavoriteIds(Set<int> ids) async {
    persistedFavorites = ids;
    savedSnapshots.add(ids);
  }

  @override
  String get invalidIdErrorMessage => 'Invalid ID';
}

class _ThrowingFavoriteDetailsBloc extends _FakeDetailsBloc {
  _ThrowingFavoriteDetailsBloc({required super.onFetch});

  @override
  Future<void> saveFavoriteIds(Set<int> ids) async {
    throw Exception('disk full');
  }
}

void main() {
  blocTest<_FakeDetailsBloc, _FakeDetailsState>(
    'drops stale response when a newer start request supersedes it',
    build: () {
      final firstCompleter = Completer<Result<String>>();
      return _FakeDetailsBloc(
        onFetch: (id, {required forceRefresh}) {
          if (id == 1) return firstCompleter.future;
          Future<void>.microtask(
            () => firstCompleter.complete(const Result.success('Item 1')),
          );
          return Future.value(const Result.success('Item 2'));
        },
      );
    },
    act: (bloc) {
      bloc.add(const _Started(1));
      bloc.add(const _Started(2));
    },
    expect: () => [
      const _FakeDetailsState(
        mediaId: 1,
        status: MediaDetailsLoadStatus.loading,
      ),
      const _FakeDetailsState(
        mediaId: 2,
        status: MediaDetailsLoadStatus.loading,
      ),
      const _FakeDetailsState(
        mediaId: 2,
        status: MediaDetailsLoadStatus.success,
        details: 'Item 2',
      ),
    ],
  );

  blocTest<_FakeDetailsBloc, _FakeDetailsState>(
    'clears previous details when starting a different mediaId',
    build: () => _FakeDetailsBloc(
      onFetch: (id, {required forceRefresh}) async =>
          Result.success('Item $id'),
    ),
    seed: () => const _FakeDetailsState(
      mediaId: 1,
      status: MediaDetailsLoadStatus.success,
      details: 'Item 1',
    ),
    act: (bloc) => bloc.add(const _Started(2)),
    expect: () => [
      const _FakeDetailsState(
        mediaId: 2,
        status: MediaDetailsLoadStatus.loading,
        details: null,
      ),
      const _FakeDetailsState(
        mediaId: 2,
        status: MediaDetailsLoadStatus.success,
        details: 'Item 2',
      ),
    ],
  );

  blocTest<_FakeDetailsBloc, _FakeDetailsState>(
    'increments refreshErrorNonce on consecutive refresh failures',
    build: () => _FakeDetailsBloc(
      onFetch: (_, {required forceRefresh}) async =>
          const Result.error(NetworkFailure()),
    ),
    seed: () => const _FakeDetailsState(
      mediaId: 1,
      status: MediaDetailsLoadStatus.success,
      details: 'Item 1',
    ),
    act: (bloc) async {
      bloc.add(const _Refreshed());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const _Refreshed());
    },
    expect: () => [
      const _FakeDetailsState(
        mediaId: 1,
        status: MediaDetailsLoadStatus.success,
        details: 'Item 1',
        isRefreshing: true,
      ),
      const _FakeDetailsState(
        mediaId: 1,
        status: MediaDetailsLoadStatus.success,
        details: 'Item 1',
        isRefreshing: false,
        refreshErrorMessage: 'No internet connection',
        refreshErrorNonce: 1,
      ),
      const _FakeDetailsState(
        mediaId: 1,
        status: MediaDetailsLoadStatus.success,
        details: 'Item 1',
        isRefreshing: true,
        refreshErrorNonce: 1,
      ),
      const _FakeDetailsState(
        mediaId: 1,
        status: MediaDetailsLoadStatus.success,
        details: 'Item 1',
        isRefreshing: false,
        refreshErrorMessage: 'No internet connection',
        refreshErrorNonce: 2,
      ),
    ],
  );

  blocTest<_FakeDetailsBloc, _FakeDetailsState>(
    'optimistically toggles favorite and persists updated unmodifiable set',
    build: () => _FakeDetailsBloc(
      initialFavorites: {99},
      onFetch: (_, {required forceRefresh}) async =>
          const Result.success('Item 7'),
    ),
    seed: () => const _FakeDetailsState(
      mediaId: 7,
      status: MediaDetailsLoadStatus.success,
      details: 'Item 7',
      isFavorite: false,
    ),
    act: (bloc) async {
      bloc.add(const _FavoriteToggled());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const _FavoriteToggled());
    },
    expect: () => [
      const _FakeDetailsState(
        mediaId: 7,
        status: MediaDetailsLoadStatus.success,
        details: 'Item 7',
        isFavorite: true,
      ),
      const _FakeDetailsState(
        mediaId: 7,
        status: MediaDetailsLoadStatus.success,
        details: 'Item 7',
        isFavorite: false,
      ),
    ],
    verify: (bloc) {
      expect(bloc.savedSnapshots, [
        {99, 7},
        {99},
      ]);
      expect(() => bloc.savedSnapshots.first.add(123), throwsUnsupportedError);
    },
  );

  blocTest<_FakeDetailsBloc, _FakeDetailsState>(
    'rolls back favorite toggle when saveFavoriteIds throws',
    build: () => _ThrowingFavoriteDetailsBloc(
      onFetch: (_, {required forceRefresh}) async =>
          const Result.success('Item 7'),
    ),
    seed: () => const _FakeDetailsState(
      mediaId: 7,
      status: MediaDetailsLoadStatus.success,
      details: 'Item 7',
      isFavorite: false,
    ),
    act: (bloc) => bloc.add(const _FavoriteToggled()),
    expect: () => [
      const _FakeDetailsState(
        mediaId: 7,
        status: MediaDetailsLoadStatus.success,
        details: 'Item 7',
        isFavorite: true,
      ),
      const _FakeDetailsState(
        mediaId: 7,
        status: MediaDetailsLoadStatus.success,
        details: 'Item 7',
        isFavorite: false,
        refreshErrorMessage: 'An unexpected error occurred',
        refreshErrorNonce: 1,
      ),
    ],
  );
}
