import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/features/watchlist/domain/entities/watchlist_media.dart';
import 'package:popular_movies/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_state.dart';

class _MockWatchlistRepository extends Mock implements WatchlistRepository {}

void main() {
  late _MockWatchlistRepository repository;
  late WatchlistCubit cubit;

  const movie550 = WatchlistMedia(
    id: 550,
    mediaType: MediaType.movie,
    title: 'Fight Club',
  );
  const tv550 = WatchlistMedia(
    id: 550,
    mediaType: MediaType.tv,
    title: 'Same ID TV Show',
  );
  const movie551 = WatchlistMedia(
    id: 551,
    mediaType: MediaType.movie,
    title: 'Second Movie',
  );

  setUpAll(() {
    registerFallbackValue(MediaType.movie);
  });

  setUp(() {
    repository = _MockWatchlistRepository();
    cubit = WatchlistCubit(repository);
  });

  tearDown(() => cubit.close());

  test('keys movie and TV items separately even with same numeric ID', () async {
    when(
      () => repository.getWatchlist(mediaType: MediaType.movie, page: 1),
    ).thenAnswer(
      (_) async => const Result.success(
        PaginatedResult(
          page: 1,
          totalPages: 1,
          totalResults: 1,
          items: [movie550],
        ),
      ),
    );
    when(
      () => repository.getWatchlist(mediaType: MediaType.tv, page: 1),
    ).thenAnswer(
      (_) async => const Result.success(
        PaginatedResult(
          page: 1,
          totalPages: 1,
          totalResults: 1,
          items: [tv550],
        ),
      ),
    );

    await cubit.syncAll();

    expect(cubit.state.isInWatchlist(MediaType.movie, 550), isTrue);
    expect(cubit.state.isInWatchlist(MediaType.tv, 550), isTrue);

    when(
      () => repository.setWatchlist(
        mediaType: MediaType.movie,
        mediaId: 550,
        watchlist: false,
      ),
    ).thenAnswer((_) async => const Result.success(null));

    await cubit.toggleWatchlist(mediaType: MediaType.movie, mediaId: 550);

    expect(cubit.state.isInWatchlist(MediaType.movie, 550), isFalse);
    expect(cubit.state.isInWatchlist(MediaType.tv, 550), isTrue);
  });

  test('optimistically toggles and rolls back on failure', () async {
    when(
      () => repository.setWatchlist(
        mediaType: MediaType.movie,
        mediaId: 550,
        watchlist: true,
      ),
    ).thenAnswer((_) async => const Result.error(NetworkFailure()));

    final emitted = <bool>[];
    final sub = cubit.stream.listen(
      (s) => emitted.add(s.isInWatchlist(MediaType.movie, 550)),
    );

    await cubit.toggleWatchlist(
      mediaType: MediaType.movie,
      mediaId: 550,
      item: movie550,
    );
    await sub.cancel();

    expect(emitted.first, isTrue);
    expect(cubit.state.isInWatchlist(MediaType.movie, 550), isFalse);
    expect(cubit.state.movies, isEmpty);
    expect(cubit.state.errorNonce, 1);
  });

  test('ignores duplicate rapid double-tap while request is in flight', () async {
    final completer = Completer<Result<void>>();
    when(
      () => repository.setWatchlist(
        mediaType: MediaType.movie,
        mediaId: 550,
        watchlist: true,
      ),
    ).thenAnswer((_) => completer.future);

    final first = cubit.toggleWatchlist(
      mediaType: MediaType.movie,
      mediaId: 550,
      item: movie550,
    );
    final second = cubit.toggleWatchlist(
      mediaType: MediaType.movie,
      mediaId: 550,
      item: movie550,
    );

    completer.complete(const Result.success(null));
    await Future.wait([first, second]);

    verify(
      () => repository.setWatchlist(
        mediaType: MediaType.movie,
        mediaId: 550,
        watchlist: true,
      ),
    ).called(1);
    expect(cubit.state.isInWatchlist(MediaType.movie, 550), isTrue);
    expect(cubit.state.inFlightKeys, isEmpty);
  });

  test('paginates with deduplication and stops at total_pages', () async {
    when(
      () => repository.getWatchlist(mediaType: MediaType.movie, page: 1),
    ).thenAnswer(
      (_) async => const Result.success(
        PaginatedResult(
          page: 1,
          totalPages: 2,
          totalResults: 2,
          items: [movie550],
        ),
      ),
    );
    when(
      () => repository.getWatchlist(mediaType: MediaType.movie, page: 2),
    ).thenAnswer(
      (_) async => const Result.success(
        PaginatedResult(
          page: 2,
          totalPages: 2,
          totalResults: 2,
          items: [movie550, movie551],
        ),
      ),
    );

    await cubit.loadTab(MediaType.movie);
    await cubit.loadNextPage(MediaType.movie);
    await cubit.loadNextPage(MediaType.movie);

    expect(cubit.state.movies.map((m) => m.id).toList(), [550, 551]);
    expect(cubit.state.hasMoreMovies, isFalse);
    verify(
      () => repository.getWatchlist(mediaType: MediaType.movie, page: 2),
    ).called(1);
    verifyNever(
      () => repository.getWatchlist(mediaType: MediaType.movie, page: 3),
    );
  });

  test('clear resets all cached watchlist state', () async {
    when(
      () => repository.getWatchlist(mediaType: MediaType.movie, page: 1),
    ).thenAnswer(
      (_) async => const Result.success(
        PaginatedResult(
          page: 1,
          totalPages: 1,
          totalResults: 1,
          items: [movie550],
        ),
      ),
    );

    await cubit.loadTab(MediaType.movie);
    expect(cubit.state.movies, isNotEmpty);

    cubit.clear();
    expect(cubit.state, const WatchlistState());
  });

  test(
    'delta rollback preserves concurrent toggle of another item',
    () async {
      final firstCompleter = Completer<Result<void>>();
      final secondCompleter = Completer<Result<void>>();

      when(
        () => repository.setWatchlist(
          mediaType: MediaType.movie,
          mediaId: 550,
          watchlist: true,
        ),
      ).thenAnswer((_) => firstCompleter.future);
      when(
        () => repository.setWatchlist(
          mediaType: MediaType.movie,
          mediaId: 551,
          watchlist: true,
        ),
      ).thenAnswer((_) => secondCompleter.future);

      final first = cubit.toggleWatchlist(
        mediaType: MediaType.movie,
        mediaId: 550,
        item: movie550,
      );
      final second = cubit.toggleWatchlist(
        mediaType: MediaType.movie,
        mediaId: 551,
        item: movie551,
      );

      // Item 551 succeeds first, then item 550 fails.
      secondCompleter.complete(const Result.success(null));
      await second;
      firstCompleter.complete(const Result.error(NetworkFailure()));
      await first;

      expect(cubit.state.isInWatchlist(MediaType.movie, 550), isFalse);
      expect(cubit.state.isInWatchlist(MediaType.movie, 551), isTrue);
      expect(cubit.state.movies.map((m) => m.id).toList(), [551]);
      expect(cubit.state.moviesTotalResults, 1);
      expect(cubit.state.errorNonce, 1);
    },
  );

  test(
    'ignores in-flight toggle completion after clear (logout)',
    () async {
      final completer = Completer<Result<void>>();
      when(
        () => repository.setWatchlist(
          mediaType: MediaType.movie,
          mediaId: 550,
          watchlist: true,
        ),
      ).thenAnswer((_) => completer.future);

      final future = cubit.toggleWatchlist(
        mediaType: MediaType.movie,
        mediaId: 550,
        item: movie550,
      );
      cubit.clear();

      completer.complete(const Result.error(NetworkFailure()));
      await future;

      expect(cubit.state, const WatchlistState());
    },
  );

  test('syncAll fetches remaining pages for >20-item bookmark keys', () async {
    const moviePage2 = WatchlistMedia(
      id: 999,
      mediaType: MediaType.movie,
      title: 'Page 2 Movie',
    );
    when(
      () => repository.getWatchlist(mediaType: MediaType.movie, page: 1),
    ).thenAnswer(
      (_) async => const Result.success(
        PaginatedResult(
          page: 1,
          totalPages: 2,
          totalResults: 2,
          items: [movie550],
        ),
      ),
    );
    when(
      () => repository.getWatchlist(mediaType: MediaType.movie, page: 2),
    ).thenAnswer(
      (_) async => const Result.success(
        PaginatedResult(
          page: 2,
          totalPages: 2,
          totalResults: 2,
          items: [moviePage2],
        ),
      ),
    );
    when(
      () => repository.getWatchlist(mediaType: MediaType.tv, page: 1),
    ).thenAnswer(
      (_) async => const Result.success(
        PaginatedResult(page: 1, totalPages: 1, totalResults: 0, items: []),
      ),
    );

    await cubit.syncAll();

    expect(cubit.state.isInWatchlist(MediaType.movie, 550), isTrue);
    expect(cubit.state.isInWatchlist(MediaType.movie, 999), isTrue);
  });

  test(
    'failed forceRefresh on initial status with optimistic item does not lock shimmer',
    () async {
      when(
        () => repository.setWatchlist(
          mediaType: MediaType.movie,
          mediaId: 550,
          watchlist: true,
        ),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => repository.getWatchlist(mediaType: MediaType.movie, page: 1),
      ).thenAnswer((_) async => const Result.error(NetworkFailure()));

      await cubit.toggleWatchlist(
        mediaType: MediaType.movie,
        mediaId: 550,
        item: movie550,
      );
      expect(cubit.state.moviesStatus, WatchlistStatus.initial);
      expect(cubit.state.movies, isNotEmpty);

      await cubit.loadTab(MediaType.movie, forceRefresh: true);

      expect(cubit.state.moviesStatus, WatchlistStatus.failure);
    },
  );

  test(
    'concurrent unbookmark during multi-page sync is not re-added by background sync',
    () async {
      const moviePage2 = WatchlistMedia(
        id: 999,
        mediaType: MediaType.movie,
        title: 'Page 2 Movie',
      );
      final page2Completer =
          Completer<Result<PaginatedResult<WatchlistMedia>>>();

      when(
        () => repository.getWatchlist(mediaType: MediaType.movie, page: 1),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult(
            page: 1,
            totalPages: 2,
            totalResults: 2,
            items: [movie550],
          ),
        ),
      );
      when(
        () => repository.getWatchlist(mediaType: MediaType.movie, page: 2),
      ).thenAnswer((_) => page2Completer.future);
      when(
        () => repository.getWatchlist(mediaType: MediaType.tv, page: 1),
      ).thenAnswer(
        (_) async => const Result.success(
          PaginatedResult(page: 1, totalPages: 1, totalResults: 0, items: []),
        ),
      );
      when(
        () => repository.setWatchlist(
          mediaType: MediaType.movie,
          mediaId: 999,
          watchlist: false,
        ),
      ).thenAnswer((_) async => const Result.success(null));

      // Seed movie 999 as bookmarked initially.
      when(
        () => repository.setWatchlist(
          mediaType: MediaType.movie,
          mediaId: 999,
          watchlist: true,
        ),
      ).thenAnswer((_) async => const Result.success(null));
      await cubit.toggleWatchlist(
        mediaType: MediaType.movie,
        mediaId: 999,
        item: moviePage2,
      );
      expect(cubit.state.isInWatchlist(MediaType.movie, 999), isTrue);

      // Start syncAll (page 2 stays in flight), then unbookmark 999.
      final syncFuture = cubit.syncAll(forceRefresh: true);
      await Future<void>.delayed(Duration.zero);
      await cubit.toggleWatchlist(
        mediaType: MediaType.movie,
        mediaId: 999,
        item: moviePage2,
      );
      expect(cubit.state.isInWatchlist(MediaType.movie, 999), isFalse);

      // Complete page 2 which still contains 999 — must NOT re-add it!
      page2Completer.complete(
        const Result.success(
          PaginatedResult(
            page: 2,
            totalPages: 2,
            totalResults: 2,
            items: [moviePage2],
          ),
        ),
      );
      await syncFuture;

      expect(cubit.state.isInWatchlist(MediaType.movie, 550), isTrue);
      expect(cubit.state.isInWatchlist(MediaType.movie, 999), isFalse);
    },
  );
}
