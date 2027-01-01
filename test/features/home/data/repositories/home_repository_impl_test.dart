import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/repositories/genre_repository.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/features/home/data/data_source/home_local_data_source.dart';
import 'package:popular_movies/features/home/data/data_source/home_remote_data_source.dart';
import 'package:popular_movies/core/data/models/movie_model.dart';
import 'package:popular_movies/core/data/models/paginated_response_model.dart';
import 'package:popular_movies/core/data/models/tv_show_model.dart';
import 'package:popular_movies/features/home/data/repositories/home_repository_impl.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';
import 'package:popular_movies/features/favorites/data/models/favorite_media_model.dart';
import 'package:popular_movies/features/home/domain/entities/movie_category.dart';

class MockHomeRemoteDataSource extends Mock implements HomeRemoteDataSource {}

class MockHomeLocalDataSource extends Mock implements HomeLocalDataSource {}

class MockGenreRepository extends Mock implements GenreRepository {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late MockHomeRemoteDataSource remoteDataSource;
  late MockHomeLocalDataSource localDataSource;
  late MockGenreRepository genreRepository;
  late MockNetworkInfo networkInfo;
  late HomeRepositoryImpl repository;

  const tGenres = [
    Genre(id: 28, name: 'Action'),
    Genre(id: 18, name: 'Drama'),
  ];

  const tGenreMap = {
    28: Genre(id: 28, name: 'Action'),
    18: Genre(id: 18, name: 'Drama'),
  };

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

    setUpAll(() {
    registerFallbackValue(
      FavoriteMediaModel(
        id: 0,
        mediaType: 'tv',
        title: '',
        overview: '',
        voteAverage: 0,
        voteCount: 0,
        savedAtMillis: 0,
        owner: 'guest',
      ),
    );
  });

  setUp(() {
    remoteDataSource = MockHomeRemoteDataSource();
    localDataSource = MockHomeLocalDataSource();
    genreRepository = MockGenreRepository();
    networkInfo = MockNetworkInfo();
    repository = HomeRepositoryImpl(
      remoteDataSource,
      localDataSource,
      genreRepository,
      networkInfo,
    );

    when(() => networkInfo.isConnected).thenAnswer((_) async => true);
    when(
      () => genreRepository.resolveGenreMapBestEffort(MediaType.movie),
    ).thenAnswer((_) async => tGenreMap);
  });

  group('getMovieGenres', () {
    test('delegates to shared GenreRepository for movie genres', () async {
      when(
        () => genreRepository.getGenres(
          MediaType.movie,
          forceRefresh: true,
        ),
      ).thenAnswer((_) async => const Result.success(tGenres));

      final result = await repository.getMovieGenres(forceRefresh: true);

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, tGenres);
      verify(
        () => genreRepository.getGenres(
          MediaType.movie,
          forceRefresh: true,
        ),
      ).called(1);
    });
  });

  group('getMovies', () {
    test(
      'fetches paginated movies for category and resolves genre names',
      () async {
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
        expect(movie.genres, tGenres);
        expect(movie.primaryGenreName, 'Action');
        expect(movie.hasGenre(18), isTrue);
      },
    );

    test('clamps page < 1 to page 1', () async {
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

  group('favorite TV shows', () {
    const tTvShow = TvShow(
      id: 202,
      name: 'Severance',
      overview: 'Work-life separation',
      genreIds: [18],
      voteAverage: 8.7,
      voteCount: 3000,
    );

    test('getFavoriteTvShowIds delegates to local data source', () {
      when(() => localDataSource.getFavoriteTvShowIds()).thenReturn({202});

      expect(repository.getFavoriteTvShowIds(), {202});
    });

    test('saveFavoriteTvShow resolves TV genres and saves locally', () async {
      when(() => localDataSource.getCachedTvShowMetadata(202)).thenReturn(null);
      when(() => localDataSource.language).thenReturn('en');
      when(
        () => genreRepository.resolveGenreMapBestEffort(MediaType.tv),
      ).thenAnswer((_) async => tGenreMap);
      when(
        () => localDataSource.saveFavoriteTvShow(any()),
      ).thenAnswer((_) async {});

      await repository.saveFavoriteTvShow(tTvShow);

      verify(
        () => genreRepository.resolveGenreMapBestEffort(MediaType.tv),
      ).called(1);
      final captured = verify(
        () => localDataSource.saveFavoriteTvShow(captureAny()),
      ).captured.single as FavoriteMediaModel;
      expect(captured.id, 202);
      expect(captured.mediaType, 'tv');
      expect(captured.title, 'Severance');
      expect(captured.resolvedGenreNames, ['Drama']);
    });

    test('removeFavoriteTvShow delegates to local data source', () async {
      when(() => localDataSource.getFavoriteTvShow(202)).thenReturn(null);
      when(
        () => localDataSource.removeFavoriteTvShow(202),
      ).thenAnswer((_) async {});

      await repository.removeFavoriteTvShow(202);

      verify(() => localDataSource.removeFavoriteTvShow(202)).called(1);
    });
  });
}
