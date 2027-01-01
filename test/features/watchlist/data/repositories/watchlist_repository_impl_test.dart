import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/data/models/movie_model.dart';
import 'package:popular_movies/core/data/models/paginated_response_model.dart';
import 'package:popular_movies/core/data/models/tv_show_model.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/repositories/genre_repository.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/secure_storage.dart';
import 'package:popular_movies/features/watchlist/data/datasource/watchlist_remote_data_source.dart';
import 'package:popular_movies/features/watchlist/data/repositories/watchlist_repository_impl.dart';

class _MockRemoteDataSource extends Mock
    implements WatchlistRemoteDataSource {}

class _MockGenreRepository extends Mock implements GenreRepository {}

class _MockNetworkInfo extends Mock implements NetworkInfo {}

class _MockSecureStorage extends Mock implements SecureStorage {}

class _MockAppPreferences extends Mock implements AppPreferences {}

void main() {
  late _MockRemoteDataSource remote;
  late _MockGenreRepository genreRepo;
  late _MockNetworkInfo networkInfo;
  late _MockSecureStorage secureStorage;
  late _MockAppPreferences appPrefs;
  late WatchlistRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(MediaType.movie);
  });

  setUp(() {
    remote = _MockRemoteDataSource();
    genreRepo = _MockGenreRepository();
    networkInfo = _MockNetworkInfo();
    secureStorage = _MockSecureStorage();
    appPrefs = _MockAppPreferences();
    repository = WatchlistRepositoryImpl(
      remote,
      genreRepo,
      networkInfo,
      secureStorage,
      appPrefs,
    );

    when(() => networkInfo.isConnected).thenAnswer((_) async => true);
    when(() => appPrefs.cleanupPending).thenReturn(false);
    when(() => appPrefs.favoritesOwner).thenReturn('account_42');
    when(
      () => secureStorage.readSessionId(),
    ).thenAnswer((_) async => 'session-abc');
    when(
      () => genreRepo.resolveGenreMapBestEffort(any()),
    ).thenAnswer((_) async => const {18: Genre(id: 18, name: 'Drama')});
  });

  test('returns NetworkFailure when offline', () async {
    when(() => networkInfo.isConnected).thenAnswer((_) async => false);

    final result = await repository.getWatchlist(mediaType: MediaType.movie);

    expect(result, isA<ResultError<dynamic>>());
    expect((result as ResultError).failure, isA<NetworkFailure>());
  });

  test('returns AuthFailure when not signed in', () async {
    when(() => appPrefs.favoritesOwner).thenReturn('guest');

    final result = await repository.getWatchlist(mediaType: MediaType.movie);

    expect(result, isA<ResultError<dynamic>>());
    expect((result as ResultError).failure, isA<AuthFailure>());
  });

  test('clamps page < 1 to 1 and maps movies with resolved genres', () async {
    when(
      () => remote.getWatchlistMovies(
        accountId: 42,
        sessionId: 'session-abc',
        page: 1,
      ),
    ).thenAnswer(
      (_) async => const PaginatedResponseModel<MovieModel>(
        page: 1,
        totalPages: 3,
        totalResults: 25,
        results: [
          MovieModel(
            id: 550,
            title: 'Fight Club',
            posterPath: '/poster.jpg',
            genreIds: [18],
            voteAverage: 8.4,
            voteCount: 1000,
          ),
        ],
      ),
    );

    final result = await repository.getWatchlist(
      mediaType: MediaType.movie,
      page: -2,
    );

    expect(result, isA<Success<dynamic>>());
    final data = (result as Success).data;
    expect(data.page, 1);
    expect(data.totalPages, 3);
    expect(data.totalResults, 25);
    expect(data.items.single.id, 550);
    expect(data.items.single.mediaType, MediaType.movie);
    expect(data.items.single.genres.single.name, 'Drama');
  });

  test('fetches TV watchlist and handles nullable fields safely', () async {
    when(
      () => remote.getWatchlistTvShows(
        accountId: 42,
        sessionId: 'session-abc',
        page: 2,
      ),
    ).thenAnswer(
      (_) async => const PaginatedResponseModel<TvShowModel>(
        page: 2,
        totalPages: 2,
        totalResults: 21,
        results: [TvShowModel(id: 550)],
      ),
    );

    final result = await repository.getWatchlist(
      mediaType: MediaType.tv,
      page: 2,
    );

    expect(result, isA<Success<dynamic>>());
    final data = (result as Success).data;
    expect(data.items.single.id, 550);
    expect(data.items.single.mediaType, MediaType.tv);
    expect(data.items.single.title, '');
    expect(data.items.single.posterUrl, isNull);
    expect(data.items.single.voteAverage, 0.0);
  });

  test('maps DioException on setWatchlist to Failure', () async {
    when(
      () => remote.setWatchlist(
        accountId: 42,
        sessionId: 'session-abc',
        mediaType: MediaType.movie,
        mediaId: 550,
        watchlist: true,
      ),
    ).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: 'account/42/watchlist'),
        error: const ServerFailure('boom'),
      ),
    );

    final result = await repository.setWatchlist(
      mediaType: MediaType.movie,
      mediaId: 550,
      watchlist: true,
    );

    expect(result, isA<ResultError<void>>());
    expect((result as ResultError).failure, isA<ServerFailure>());
  });
}
