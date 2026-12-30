import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/data/models/paginated_response_model.dart';
import 'package:popular_movies/core/data/models/tv_show_model.dart';
import 'package:popular_movies/core/domain/repositories/genre_repository.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/features/all_tv_shows/data/datasource/tv_shows_local_data_source.dart';
import 'package:popular_movies/features/all_tv_shows/data/datasource/tv_shows_remote_data_source.dart';
import 'package:popular_movies/features/all_tv_shows/data/repositories/tv_shows_repository_impl.dart';
import 'package:popular_movies/features/all_tv_shows/domain/entities/tv_show_category.dart';

class _MockTvShowsRemoteDataSource extends Mock
    implements TvShowsRemoteDataSource {}

class _MockTvShowsLocalDataSource extends Mock
    implements TvShowsLocalDataSource {}

class _MockNetworkInfo extends Mock implements NetworkInfo {}

class _MockGenreRepository extends Mock implements GenreRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(TvShowCategory.popular);
  });

  late _MockTvShowsRemoteDataSource remoteDataSource;
  late _MockTvShowsLocalDataSource localDataSource;
  late _MockNetworkInfo networkInfo;
  late _MockGenreRepository genreRepository;
  late TvShowsRepositoryImpl repository;

  const tShowModel = TvShowModel(
    id: 1396,
    name: 'Breaking Bad',
    overview: 'A chemistry teacher turns to making meth.',
    genreIds: [18, 80],
    firstAirDate: '2008-01-20',
    originalLanguage: 'en',
    posterPath: '/ggFHVNu6YYI5L9pCfOacjizRGt.jpg',
    backdropPath: '/bsNm9z2TJfe0WO3RedPGWQ8mG1X.jpg',
    voteAverage: 8.9,
    voteCount: 11543,
  );

  const tResponse = PaginatedResponseModel<TvShowModel>(
    page: 1,
    results: [tShowModel],
    totalPages: 10,
    totalResults: 200,
  );

  setUp(() {
    remoteDataSource = _MockTvShowsRemoteDataSource();
    localDataSource = _MockTvShowsLocalDataSource();
    networkInfo = _MockNetworkInfo();
    genreRepository = _MockGenreRepository();
    repository = TvShowsRepositoryImpl(
      remoteDataSource,
      localDataSource,
      networkInfo,
      genreRepository,
    );
  });

  group('getTvShows', () {
    for (final category in TvShowCategory.values) {
      test('fetches and maps TV shows for $category when online', () async {
        when(() => networkInfo.isConnected).thenAnswer((_) async => true);
        when(
          () => remoteDataSource.getTvShows(category: category, page: 1),
        ).thenAnswer((_) async => tResponse);

        final result = await repository.getTvShows(category: category, page: 1);

        expect(result.isSuccess, isTrue);
        final page = result.valueOrNull!;
        expect(page.page, 1);
        expect(page.totalPages, 10);
        expect(page.totalResults, 200);
        expect(page.hasMore, isTrue);
        expect(page.items, hasLength(1));
        expect(page.items.first.id, 1396);
        expect(page.items.first.name, 'Breaking Bad');
        expect(page.items.first.originalLanguage, 'en');
        expect(
          page.items.first.posterUrl,
          'https://image.tmdb.org/t/p/w500/ggFHVNu6YYI5L9pCfOacjizRGt.jpg',
        );
        verify(
          () => remoteDataSource.getTvShows(category: category, page: 1),
        ).called(1);
      });
    }

    test('clamps invalid page numbers to 1', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(
        () => remoteDataSource.getTvShows(
          category: TvShowCategory.popular,
          page: 1,
        ),
      ).thenAnswer((_) async => tResponse);

      await repository.getTvShows(category: TvShowCategory.popular, page: 0);
      await repository.getTvShows(category: TvShowCategory.popular, page: -2);

      verify(
        () => remoteDataSource.getTvShows(
          category: TvShowCategory.popular,
          page: 1,
        ),
      ).called(2);
    });

    test(
      'returns NetworkFailure when offline without calling remote',
      () async {
        when(() => networkInfo.isConnected).thenAnswer((_) async => false);

        final result = await repository.getTvShows(
          category: TvShowCategory.topRated,
        );

        expect(result.isError, isTrue);
        expect(result.failureOrNull, isA<NetworkFailure>());
        verifyNever(
          () => remoteDataSource.getTvShows(
            category: any(named: 'category'),
            page: any(named: 'page'),
          ),
        );
      },
    );

    test('maps DioException carrying Failure directly', () async {
      final requestOptions = RequestOptions(path: 'tv/popular');
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(
        () => remoteDataSource.getTvShows(
          category: TvShowCategory.popular,
          page: 1,
        ),
      ).thenThrow(
        DioException(
          requestOptions: requestOptions,
          error: const ServerFailure('Server unavailable'),
        ),
      );

      final result = await repository.getTvShows(
        category: TvShowCategory.popular,
      );

      expect(result.failureOrNull, const ServerFailure('Server unavailable'));
    });

    test('maps raw DioException timeout to TimeoutFailure', () async {
      final requestOptions = RequestOptions(path: 'tv/popular');
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(
        () => remoteDataSource.getTvShows(
          category: TvShowCategory.popular,
          page: 1,
        ),
      ).thenThrow(
        DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.connectionTimeout,
        ),
      );

      final result = await repository.getTvShows(
        category: TvShowCategory.popular,
      );

      expect(result.failureOrNull, isA<TimeoutFailure>());
    });
  });

  group('favorites delegation', () {
    test('delegates getFavoriteTvShowIds to local data source', () {
      when(
        () => localDataSource.getFavoriteTvShowIds(),
      ).thenReturn({1396, 94605});

      expect(repository.getFavoriteTvShowIds(), {1396, 94605});
      verify(() => localDataSource.getFavoriteTvShowIds()).called(1);
    });

    test('delegates saveFavoriteTvShowIds to local data source', () async {
      when(() => localDataSource.getFavoriteTvShowIds()).thenReturn(const {});
      when(
        () => localDataSource.saveFavoriteTvShowIds({1396}),
      ).thenAnswer((_) async {});

      await repository.saveFavoriteTvShowIds({1396});
      verify(() => localDataSource.saveFavoriteTvShowIds({1396})).called(1);
    });
  });
}
