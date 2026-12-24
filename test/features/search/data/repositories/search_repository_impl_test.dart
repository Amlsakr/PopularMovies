import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/data/models/movie_model.dart';
import 'package:popular_movies/core/data/models/paginated_response_model.dart';
import 'package:popular_movies/core/data/models/tv_show_model.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/repositories/genre_repository.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/features/search/data/datasource/search_local_data_source.dart';
import 'package:popular_movies/features/search/data/datasource/search_remote_data_source.dart';
import 'package:popular_movies/features/search/data/repositories/search_repository_impl.dart';
import 'package:popular_movies/features/search/domain/entities/search_media_type.dart';
import 'package:popular_movies/features/search/domain/entities/search_result_item.dart';

class MockSearchRemoteDataSource extends Mock
    implements SearchRemoteDataSource {}

class MockSearchLocalDataSource extends Mock implements SearchLocalDataSource {}

class MockGenreRepository extends Mock implements GenreRepository {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late MockSearchRemoteDataSource remoteDataSource;
  late MockSearchLocalDataSource localDataSource;
  late MockGenreRepository genreRepository;
  late MockNetworkInfo networkInfo;
  late SearchRepositoryImpl repository;

  const tMovieGenreMap = {
    12: Genre(id: 12, name: 'Adventure'),
    878: Genre(id: 878, name: 'Sci-Fi'),
  };

  const tTvGenreMap = {
    18: Genre(id: 18, name: 'Drama'),
    10765: Genre(id: 10765, name: 'Sci-Fi & Fantasy'),
  };

  const tStarWarsModel = MovieModel(
    id: 11,
    title: 'Star Wars',
    overview:
        'Princess Leia is captured by Imperial forces as Luke Skywalker and Han Solo unite to restore peace.',
    posterPath: '/star_wars.jpg',
    backdropPath: '/star_wars_bg.jpg',
    genreIds: [12, 878],
    releaseDate: '1977-05-25',
    voteAverage: 8.2,
    voteCount: 20100,
    popularity: 180.4,
    originalLanguage: 'en',
  );

  const tAndorModel = TvShowModel(
    id: 83867,
    name: 'Andor',
    overview: 'Prequel series to Star Wars Rogue One.',
    posterPath: '/andor.jpg',
    genreIds: [18, 10765],
    firstAirDate: '2022-09-21',
    voteAverage: 8.3,
    voteCount: 1400,
    originalLanguage: 'en',
  );

  setUpAll(() {
    registerFallbackValue(MediaType.movie);
  });

  setUp(() {
    remoteDataSource = MockSearchRemoteDataSource();
    localDataSource = MockSearchLocalDataSource();
    genreRepository = MockGenreRepository();
    networkInfo = MockNetworkInfo();
    repository = SearchRepositoryImpl(
      remoteDataSource,
      localDataSource,
      genreRepository,
      networkInfo,
    );

    when(() => networkInfo.isConnected).thenAnswer((_) async => true);
    when(
      () => genreRepository.resolveGenreMapBestEffort(MediaType.movie),
    ).thenAnswer((_) async => tMovieGenreMap);
    when(
      () => genreRepository.resolveGenreMapBestEffort(MediaType.tv),
    ).thenAnswer((_) async => tTvGenreMap);
    when(
      () => localDataSource.getCachedItemMetadata(
        id: any(named: 'id'),
        mediaType: any(named: 'mediaType'),
      ),
    ).thenReturn(null);
  });

  group('getGenres', () {
    test('delegates to shared GenreRepository', () async {
      const expected = [
        Genre(id: 12, name: 'Adventure'),
        Genre(id: 878, name: 'Sci-Fi'),
      ];
      when(
        () => genreRepository.getGenres(MediaType.movie, forceRefresh: false),
      ).thenAnswer((_) async => const Result.success(expected));

      final result = await repository.getGenres(SearchMediaType.movie);

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, expected);
      verify(
        () => genreRepository.getGenres(MediaType.movie, forceRefresh: false),
      ).called(1);
    });
  });

  group('searchMedia', () {
    test(
      'searches movies with year filter, resolves genres via GenreRepository, and hydrates cached runtime',
      () async {
        when(
          () => localDataSource.getCachedItemMetadata(
            id: 11,
            mediaType: SearchMediaType.movie,
          ),
        ).thenReturn(const CachedSearchItemMetadata(runtimeMinutes: 121));
        when(
          () => remoteDataSource.searchMovies(
            query: 'Star Wars',
            year: 1977,
            page: 1,
          ),
        ).thenAnswer(
          (_) async => const PaginatedResponseModel<MovieModel>(
            page: 1,
            results: [tStarWarsModel],
            totalPages: 1,
            totalResults: 1,
          ),
        );

        final result = await repository.searchMedia(
          query: 'Star Wars',
          mediaType: SearchMediaType.movie,
          year: 1977,
          page: 1,
        );

        expect(result.isSuccess, isTrue);
        final page = result.valueOrNull!;
        expect(page.totalResults, 1);
        expect(page.hasMore, isFalse);

        final item = page.items.single;
        expect(item.id, 11);
        expect(item.mediaType, SearchMediaType.movie);
        expect(item.title, 'Star Wars');
        expect(item.releaseYear, '1977');
        expect(item.runtimeMinutes, 121);
        expect(item.posterUrl, '${ApiConstants.imageBaseUrl}/star_wars.jpg');
        expect(item.genres, const [
          Genre(id: 12, name: 'Adventure'),
          Genre(id: 878, name: 'Sci-Fi'),
        ]);
      },
    );

    test('searches TV shows and resolves TV genres via GenreRepository', () async {
      when(
        () => remoteDataSource.searchTvShows(
          query: 'Andor',
          year: 2022,
          page: 1,
        ),
      ).thenAnswer(
        (_) async => const PaginatedResponseModel<TvShowModel>(
          page: 1,
          results: [tAndorModel],
          totalPages: 2,
          totalResults: 25,
        ),
      );

      final result = await repository.searchMedia(
        query: 'Andor',
        mediaType: SearchMediaType.tv,
        year: 2022,
        page: 1,
      );

      expect(result.isSuccess, isTrue);
      final page = result.valueOrNull!;
      expect(page.hasMore, isTrue);
      final item = page.items.single;
      expect(item.mediaType, SearchMediaType.tv);
      expect(item.title, 'Andor');
      expect(item.releaseYear, '2022');
      expect(item.genres, const [
        Genre(id: 18, name: 'Drama'),
        Genre(id: 10765, name: 'Sci-Fi & Fantasy'),
      ]);
    });

    test('clamps page < 1 to page 1', () async {
      when(
        () => remoteDataSource.searchMovies(query: '', year: null, page: 1),
      ).thenAnswer(
        (_) async => const PaginatedResponseModel<MovieModel>(
          page: 1,
          results: [],
          totalPages: 1,
          totalResults: 0,
        ),
      );

      final result = await repository.searchMedia(
        query: '',
        mediaType: SearchMediaType.movie,
        page: -3,
      );

      expect(result.isSuccess, isTrue);
      verify(
        () => remoteDataSource.searchMovies(query: '', year: null, page: 1),
      ).called(1);
    });

    test('returns NetworkFailure when offline', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);

      final result = await repository.searchMedia(
        query: 'Star',
        mediaType: SearchMediaType.movie,
      );

      expect(result.isError, isTrue);
      expect(result.failureOrNull, isA<NetworkFailure>());
      verifyNever(
        () => remoteDataSource.searchMovies(
          query: any(named: 'query'),
          year: any(named: 'year'),
          page: any(named: 'page'),
        ),
      );
    });

    test('maps DioException error Failure cleanly', () async {
      when(
        () => remoteDataSource.searchMovies(query: 'Dune', year: null, page: 1),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: ApiConstants.searchMovies),
          error: const TimeoutFailure(),
        ),
      );

      final result = await repository.searchMedia(
        query: 'Dune',
        mediaType: SearchMediaType.movie,
      );

      expect(result.isError, isTrue);
      expect(result.failureOrNull, isA<TimeoutFailure>());
    });
  });

  group('hydrateCachedMetadata & favorites', () {
    test('hydrates runtime for items after details are cached', () {
      const item = SearchResultItem(
        id: 11,
        mediaType: SearchMediaType.movie,
        title: 'Star Wars',
        overview: 'Sci-fi classic',
      );
      when(
        () => localDataSource.getCachedItemMetadata(
          id: 11,
          mediaType: SearchMediaType.movie,
        ),
      ).thenReturn(const CachedSearchItemMetadata(runtimeMinutes: 121));

      final hydrated = repository.hydrateCachedMetadata(const [item]);

      expect(hydrated.single.runtimeMinutes, 121);
    });

    test('delegates getFavoriteIds and saveFavoriteIds by mediaType', () async {
      when(
        () => localDataSource.getFavoriteIds(SearchMediaType.tv),
      ).thenReturn(const {83867});
      when(
        () => localDataSource.saveFavoriteIds(SearchMediaType.tv, {83867}),
      ).thenAnswer((_) async {});

      expect(repository.getFavoriteIds(SearchMediaType.tv), const {83867});
      await repository.saveFavoriteIds(SearchMediaType.tv, const {83867});

      verify(
        () => localDataSource.saveFavoriteIds(SearchMediaType.tv, {83867}),
      ).called(1);
    });
  });
}
