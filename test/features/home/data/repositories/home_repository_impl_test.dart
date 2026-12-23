import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/features/home/data/data_source/home_local_data_source.dart';
import 'package:popular_movies/features/home/data/data_source/home_remote_data_source.dart';
import 'package:popular_movies/features/home/data/models/genre_model.dart';
import 'package:popular_movies/features/home/data/models/movie_model.dart';
import 'package:popular_movies/features/home/data/models/paginated_response_model.dart';
import 'package:popular_movies/features/home/data/models/tv_show_model.dart';
import 'package:popular_movies/features/home/data/repositories/home_repository_impl.dart';
import 'package:popular_movies/features/home/domain/entities/genre.dart';
import 'package:popular_movies/features/home/domain/entities/movie_category.dart';

class MockHomeRemoteDataSource extends Mock implements HomeRemoteDataSource {}

class MockHomeLocalDataSource extends Mock implements HomeLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late MockHomeRemoteDataSource remoteDataSource;
  late MockHomeLocalDataSource localDataSource;
  late MockNetworkInfo networkInfo;
  late HomeRepositoryImpl repository;

  const tGenreModels = [
    GenreModel(id: 28, name: 'Action'),
    GenreModel(id: 18, name: 'Drama'),
  ];

  const tMovieModel = MovieModel(
    id: 101,
    title: 'Dune',
    overview: 'A mythic journey',
    posterPath: '/dune.jpg',
    backdropPath: '/dune_bg.jpg',
    genreIds: [28, 18],
    voteAverage: 8.2,
    voteCount: 5000,
    popularity: 250.5,
  );

  const tTvShowModel = TvShowModel(
    id: 202,
    name: 'Severance',
    overview: 'Work-life separation',
    posterPath: '/sev.jpg',
    genreIds: [18],
    voteAverage: 8.7,
    voteCount: 3000,
    originCountry: ['US'],
  );

  setUp(() {
    remoteDataSource = MockHomeRemoteDataSource();
    localDataSource = MockHomeLocalDataSource();
    networkInfo = MockNetworkInfo();
    repository = HomeRepositoryImpl(
      remoteDataSource,
      localDataSource,
      networkInfo,
    );

    when(() => networkInfo.isConnected).thenAnswer((_) async => true);
    when(() => localDataSource.getCachedGenres()).thenReturn(const []);
    when(() => localDataSource.cacheGenres(any())).thenAnswer((_) async {});
  });

  group('getMovieGenres', () {
    test('returns local cached genres without calling remote', () async {
      when(() => localDataSource.getCachedGenres()).thenReturn(tGenreModels);

      final result = await repository.getMovieGenres();

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, const [
        Genre(id: 28, name: 'Action'),
        Genre(id: 18, name: 'Drama'),
      ]);
      verifyNever(() => remoteDataSource.getMovieGenres());
      verifyNever(() => networkInfo.isConnected);
    });

    test(
      'fetches from remote and caches locally when cache is empty',
      () async {
        when(
          () => remoteDataSource.getMovieGenres(),
        ).thenAnswer((_) async => tGenreModels);

        final first = await repository.getMovieGenres();
        final second = await repository.getMovieGenres();

        expect(first.isSuccess, isTrue);
        expect(second.valueOrNull, first.valueOrNull);
        verify(() => remoteDataSource.getMovieGenres()).called(1);
        verify(() => localDataSource.cacheGenres(tGenreModels)).called(1);
      },
    );

    test('forceRefresh bypasses memory and local cache', () async {
      when(() => localDataSource.getCachedGenres()).thenReturn(tGenreModels);
      when(
        () => remoteDataSource.getMovieGenres(),
      ).thenAnswer((_) async => tGenreModels);

      await repository.getMovieGenres();
      await repository.getMovieGenres(forceRefresh: true);

      verify(() => remoteDataSource.getMovieGenres()).called(1);
    });

    test('returns NetworkFailure when offline and cache is empty', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);

      final result = await repository.getMovieGenres();

      expect(result.isError, isTrue);
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('getMovies', () {
    test(
      'fetches paginated movies for category and resolves genre names',
      () async {
        when(() => localDataSource.getCachedGenres()).thenReturn(tGenreModels);
        when(
          () => remoteDataSource.getMovies(
            category: MovieCategory.topRated,
            page: 2,
          ),
        ).thenAnswer(
          (_) async => const PaginatedResponseModel<MovieModel>(
            page: 2,
            results: [tMovieModel],
            totalPages: 5,
            totalResults: 100,
          ),
        );

        final result = await repository.getMovies(
          category: MovieCategory.topRated,
          page: 2,
        );

        expect(result.isSuccess, isTrue);
        final page = result.valueOrNull!;
        expect(page.page, 2);
        expect(page.totalPages, 5);
        expect(page.hasMore, isTrue);
        expect(page.nextPage, 3);
        expect(page.items, hasLength(1));

        final movie = page.items.first;
        expect(movie.id, 101);
        expect(movie.posterUrl, '${ApiConstants.imageBaseUrl}/dune.jpg');
        expect(movie.genres, const [
          Genre(id: 28, name: 'Action'),
          Genre(id: 18, name: 'Drama'),
        ]);
        expect(movie.primaryGenreName, 'Action');
        expect(movie.hasGenre(18), isTrue);
      },
    );

    test('clamps page < 1 to page 1', () async {
      when(() => localDataSource.getCachedGenres()).thenReturn(tGenreModels);
      when(
        () => remoteDataSource.getMovies(
          category: MovieCategory.upcoming,
          page: 1,
        ),
      ).thenAnswer(
        (_) async => const PaginatedResponseModel<MovieModel>(
          page: 1,
          results: [],
          totalPages: 1,
          totalResults: 0,
        ),
      );

      final result = await repository.getMovies(
        category: MovieCategory.upcoming,
        page: 0,
      );

      expect(result.isSuccess, isTrue);
      verify(
        () => remoteDataSource.getMovies(
          category: MovieCategory.upcoming,
          page: 1,
        ),
      ).called(1);
    });

    test('maps DioException error Failure cleanly', () async {
      when(
        () => remoteDataSource.getMovies(
          category: MovieCategory.nowPlaying,
          page: 1,
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: ApiConstants.nowPlayingMovies),
          error: const TimeoutFailure(),
        ),
      );

      final result = await repository.getMovies(
        category: MovieCategory.nowPlaying,
      );

      expect(result.isError, isTrue);
      expect(result.failureOrNull, isA<TimeoutFailure>());
    });
  });

  group('getPopularTvShows', () {
    test('returns paginated TV shows mapped to domain entities', () async {
      when(() => remoteDataSource.getPopularTvShows(page: 1)).thenAnswer(
        (_) async => const PaginatedResponseModel<TvShowModel>(
          page: 1,
          results: [tTvShowModel],
          totalPages: 1,
          totalResults: 1,
        ),
      );

      final result = await repository.getPopularTvShows();

      expect(result.isSuccess, isTrue);
      final page = result.valueOrNull!;
      expect(page.hasMore, isFalse);
      expect(page.items.first.name, 'Severance');
      expect(
        page.items.first.posterUrl,
        '${ApiConstants.imageBaseUrl}/sev.jpg',
      );
    });
  });
}
