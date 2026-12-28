import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/features/favorites/data/datasource/favorites_local_data_source.dart';
import 'package:popular_movies/features/movie_details/data/datasource/movie_details_local_data_source.dart';
import 'package:popular_movies/features/movie_details/data/datasource/movie_details_remote_data_source.dart';
import 'package:popular_movies/features/movie_details/data/mappers/movie_details_mappers.dart';
import 'package:popular_movies/features/movie_details/data/models/movie_details_model.dart';
import 'package:popular_movies/features/movie_details/data/repositories/movie_details_repository_impl.dart';
import 'package:popular_movies/features/movie_details/domain/entities/movie_details.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockMovieDetailsRemoteDataSource extends Mock
    implements MovieDetailsRemoteDataSource {}

class MockMovieDetailsLocalDataSource extends Mock
    implements MovieDetailsLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

class MockFavoritesLocalDataSource extends Mock
    implements FavoritesLocalDataSource {}

void main() {
  late MockMovieDetailsRemoteDataSource remoteDataSource;
  late MockMovieDetailsLocalDataSource localDataSource;
  late MockNetworkInfo networkInfo;
  late DateTime fakeNow;
  late MovieDetailsRepositoryImpl repository;

  const tMovieId = 1595124;

  final tSampleJson = <String, dynamic>{
    'adult': false,
    'backdrop_path': '/g1bEboMx1a8JCg1jXeDCh24RtgW.jpg',
    'belongs_to_collection': null,
    'budget': 0,
    'genres': [
      {'id': 16, 'name': 'Animation'},
      {'id': 10751, 'name': 'Family'},
      {'id': 35, 'name': 'Comedy'},
      {'id': 12, 'name': 'Adventure'},
      {'id': 14, 'name': 'Fantasy'},
    ],
    'homepage': 'https://www.netflix.com/title/81212809',
    'id': 1595124,
    'imdb_id': 'tt14413964',
    'origin_country': ['US'],
    'original_language': 'en',
    'original_title': 'Steps',
    'overview':
        'After being blamed for disrupting the Royal Ball with a stolen magic wand, a misunderstood stepsister accidentally turns her sister into a frog and must team up with Cinderella and an unlikely ally to save the kingdom and rewrite their fairytale ending.',
    'popularity': 31.0587,
    'poster_path': '/jtfCcWZ3ZyKdgi0u7JVOxEOSSJP.jpg',
    'production_companies': [
      {
        'id': 24022,
        'logo_path': '/aIjT1pYb83Hluuq39idD41r71ze.png',
        'name': 'Paper Kite Productions',
        'origin_country': 'US',
      },
      {
        'id': 171251,
        'logo_path': '/AqUAfMC270bGGK09Nh3mycwT1hY.png',
        'name': 'Netflix Animation Studios',
        'origin_country': 'US',
      },
    ],
    'production_countries': [
      {'iso_3166_1': 'US', 'name': 'United States'},
    ],
    'release_date': '2026-11-20',
    'revenue': 0,
    'runtime': 107,
    'softcore': false,
    'spoken_languages': [
      {'english_name': 'English', 'iso_639_1': 'en', 'name': 'English'},
    ],
    'status': 'Released',
    'tagline': 'At midnight, we ride.',
    'title': 'Steps',
    'video': false,
    'vote_average': 7.442,
    'vote_count': 257,
  };

  const tMovieDetailsModel = MovieDetailsModel(
    id: tMovieId,
    title: 'Steps',
    originalTitle: 'Steps',
    tagline: 'At midnight, we ride.',
    overview: 'A misunderstood stepsister teams up with Cinderella.',
    backdropPath: '/g1bEboMx1a8JCg1jXeDCh24RtgW.jpg',
    posterPath: '/jtfCcWZ3ZyKdgi0u7JVOxEOSSJP.jpg',
    releaseDate: '2026-11-20',
    runtime: 107,
    status: 'Released',
    voteAverage: 7.442,
    voteCount: 257,
    popularity: 31.0587,
    originalLanguage: 'en',
    originCountry: ['US'],
    imdbId: 'tt14413964',
    homepage: 'https://www.netflix.com/title/81212809',
    genres: [
      GenreModel(id: 16, name: 'Animation'),
      GenreModel(id: 10751, name: 'Family'),
    ],
    productionCompanies: [
      ProductionCompanyModel(
        id: 24022,
        logoPath: '/aIjT1pYb83Hluuq39idD41r71ze.png',
        name: 'Paper Kite Productions',
        originCountry: 'US',
      ),
    ],
    productionCountries: [
      ProductionCountryModel(iso31661: 'US', name: 'United States'),
    ],
    spokenLanguages: [
      SpokenLanguageModel(
        englishName: 'English',
        iso6391: 'en',
        name: 'English',
      ),
    ],
  );

  setUpAll(() {
    registerFallbackValue(tMovieDetailsModel);
  });

  setUp(() {
    remoteDataSource = MockMovieDetailsRemoteDataSource();
    localDataSource = MockMovieDetailsLocalDataSource();
    when(() => localDataSource.language).thenReturn('en');
    networkInfo = MockNetworkInfo();
    fakeNow = DateTime(2026, 12, 21, 12);
    repository = MovieDetailsRepositoryImpl.withClock(
      remoteDataSource,
      localDataSource,
      networkInfo,
      () => fakeNow,
    );

    when(() => networkInfo.isConnected).thenAnswer((_) async => true);
    when(() => localDataSource.getCachedMovieDetails(any())).thenReturn(null);
    when(
      () => localDataSource.getCachedMovieDetailsTimestamp(any()),
    ).thenAnswer((_) => fakeNow);
    when(
      () => localDataSource.cacheMovieDetails(
        any(),
        any(),
        cachedAt: any(named: 'cachedAt'),
      ),
    ).thenAnswer((_) async {});
  });

  test('separates persisted and in-memory details by language', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final mockFavorites = MockFavoritesLocalDataSource();
    final local = MovieDetailsLocalDataSourceImpl(prefs, mockFavorites);
    final repo = MovieDetailsRepositoryImpl.withClock(
      remoteDataSource,
      local,
      networkInfo,
      () => fakeNow,
    );
    when(
      () => remoteDataSource.getMovieDetails(tMovieId),
    ).thenAnswer((_) async => tMovieDetailsModel);
    await repo.getMovieDetails(tMovieId);
    expect(local.getCachedMovieDetails(tMovieId), isNotNull);
    await prefs.setString(AppConstants.prefsKeyLang, 'ar');
    expect(local.getCachedMovieDetails(tMovieId), isNull);
    expect(local.getCachedMovieDetailsTimestamp(tMovieId), isNull);
    await repo.getMovieDetails(tMovieId);
    await prefs.setString(AppConstants.prefsKeyLang, 'en');
    await repo.getMovieDetails(tMovieId);
    verify(() => remoteDataSource.getMovieDetails(tMovieId)).called(2);
  });
  group('MovieDetailsModel JSON serialization & mapping', () {
    test('parses TMDB movie details response payload accurately', () {
      final parsed = MovieDetailsModel.fromJson(tSampleJson);

      expect(parsed.id, 1595124);
      expect(parsed.title, 'Steps');
      expect(parsed.tagline, 'At midnight, we ride.');
      expect(parsed.runtime, 107);
      expect(parsed.genres, hasLength(5));
      expect(parsed.productionCompanies, hasLength(2));
      expect(parsed.belongsToCollection, isNull);
      expect(parsed.voteAverage, 7.442);
      expect(parsed.voteCount, 257);

      final roundTrip = MovieDetailsModel.fromJson(parsed.toJson());
      expect(roundTrip, parsed);
    });

    test('falls back to originalTitle when title is empty or whitespace', () {
      const emptyTitleModel = MovieDetailsModel(
        id: 77,
        title: '   ',
        originalTitle: 'Le Fabuleux Destin',
      );

      final entity = emptyTitleModel.toEntity();
      expect(entity.title, 'Le Fabuleux Destin');
    });

    test(
      'maps missing title and originalTitle to empty string and sanitizes stats',
      () {
        const missingModel = MovieDetailsModel(
          id: 12,
          title: '   ',
          originalTitle: '',
          voteAverage: double.nan,
          voteCount: -3,
        );

        final entity = missingModel.toEntity();
        expect(entity.title, isEmpty);
        expect(entity.voteAverage, 0.0);
        expect(entity.voteCount, 0);
      },
    );

    test('releaseYear validates 4-digit year prefix safely', () {
      const malformedDateDetails = MovieDetails(
        id: 88,
        title: 'Mystery',
        releaseDate: 'Unknown',
      );
      expect(malformedDateDetails.releaseYear, isNull);
    });
  });

  group('MovieDetailsLocalDataSource corruption safety', () {
    test(
      'returns null / empty set instead of throwing TypeError on wrong preference types',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          '${AppConstants.prefsKeyMovieDetailsPrefix}en_$tMovieId': 12345,
          AppConstants.prefsKeyFavoriteMovieIds: 'not-a-string-list',
        });
        final prefs = await SharedPreferences.getInstance();
        final mockFavorites = MockFavoritesLocalDataSource();
        when(() => mockFavorites.getFavoriteIds(MediaType.movie))
            .thenReturn(const {});
        final realLocal = MovieDetailsLocalDataSourceImpl(prefs, mockFavorites);

        expect(realLocal.getCachedMovieDetails(tMovieId), isNull);
        expect(realLocal.getCachedMovieDetailsTimestamp(tMovieId), isNull);
        expect(realLocal.getFavoriteMovieIds(), isEmpty);
      },
    );
  });

  group('getMovieDetails', () {
    test(
      'returns fresh local cached movie details without calling remote',
      () async {
        when(
          () => localDataSource.getCachedMovieDetails(tMovieId),
        ).thenReturn(tMovieDetailsModel);
        when(
          () => localDataSource.getCachedMovieDetailsTimestamp(tMovieId),
        ).thenReturn(fakeNow.subtract(const Duration(minutes: 10)));

        final result = await repository.getMovieDetails(tMovieId);

        expect(result.isSuccess, isTrue);
        final details = result.valueOrNull!;
        expect(details.id, tMovieId);
        expect(details.title, 'Steps');
        expect(details.releaseYear, '2026');
        expect(
          details.posterUrl,
          '${ApiConstants.imageBaseUrl}/jtfCcWZ3ZyKdgi0u7JVOxEOSSJP.jpg',
        );
        expect(
          details.backdropUrl,
          '${ApiConstants.imageBaseUrl}/g1bEboMx1a8JCg1jXeDCh24RtgW.jpg',
        );
        expect(details.genres, const [
          Genre(id: 16, name: 'Animation'),
          Genre(id: 10751, name: 'Family'),
        ]);
        verifyNever(() => remoteDataSource.getMovieDetails(any()));
        verifyNever(() => networkInfo.isConnected);
      },
    );

    test(
      'refreshes from remote when local cache exceeds TTL while online',
      () async {
        const refreshedModel = MovieDetailsModel(
          id: tMovieId,
          title: 'Steps',
          voteAverage: 8.1,
          voteCount: 512,
        );
        when(
          () => localDataSource.getCachedMovieDetails(tMovieId),
        ).thenReturn(tMovieDetailsModel);
        when(
          () => localDataSource.getCachedMovieDetailsTimestamp(tMovieId),
        ).thenReturn(fakeNow.subtract(const Duration(minutes: 45)));
        when(
          () => remoteDataSource.getMovieDetails(tMovieId),
        ).thenAnswer((_) async => refreshedModel);

        final result = await repository.getMovieDetails(tMovieId);

        expect(result.isSuccess, isTrue);
        expect(result.valueOrNull!.voteCount, 512);
        verify(() => remoteDataSource.getMovieDetails(tMovieId)).called(1);
      },
    );

    test(
      'falls back to expired local cache when offline instead of failing',
      () async {
        when(
          () => localDataSource.getCachedMovieDetails(tMovieId),
        ).thenReturn(tMovieDetailsModel);
        when(
          () => localDataSource.getCachedMovieDetailsTimestamp(tMovieId),
        ).thenReturn(fakeNow.subtract(const Duration(hours: 3)));
        when(() => networkInfo.isConnected).thenAnswer((_) async => false);

        final result = await repository.getMovieDetails(tMovieId);

        expect(result.isSuccess, isTrue);
        expect(result.valueOrNull!.title, 'Steps');
        verifyNever(() => remoteDataSource.getMovieDetails(any()));
      },
    );

    test(
      'fetches from remote and writes to local cache when cache is empty',
      () async {
        when(
          () => remoteDataSource.getMovieDetails(tMovieId),
        ).thenAnswer((_) async => tMovieDetailsModel);

        final first = await repository.getMovieDetails(tMovieId);
        final second = await repository.getMovieDetails(tMovieId);

        expect(first.isSuccess, isTrue);
        expect(second.valueOrNull, first.valueOrNull);
        verify(() => remoteDataSource.getMovieDetails(tMovieId)).called(1);
        verify(
          () => localDataSource.cacheMovieDetails(
            tMovieId,
            tMovieDetailsModel,
            cachedAt: fakeNow,
          ),
        ).called(1);
        expect(
          first.valueOrNull!.productionCompanies.first.logoUrl,
          '${ApiConstants.imageBaseUrl}/aIjT1pYb83Hluuq39idD41r71ze.png',
        );
      },
    );

    test('caps in-memory cache at movieDetailsMemoryCacheMaxEntries', () async {
      when(() => remoteDataSource.getMovieDetails(any())).thenAnswer((
        invocation,
      ) async {
        final id = invocation.positionalArguments.first as int;
        return MovieDetailsModel(id: id, title: 'Movie $id');
      });

      final totalToInsert = AppConstants.movieDetailsMemoryCacheMaxEntries + 5;
      for (var id = 1; id <= totalToInsert; id++) {
        await repository.getMovieDetails(id);
      }

      expect(
        repository.memoryCacheSize,
        AppConstants.movieDetailsMemoryCacheMaxEntries,
      );
    });

    test('forceRefresh bypasses memory and local cache', () async {
      when(
        () => localDataSource.getCachedMovieDetails(tMovieId),
      ).thenReturn(tMovieDetailsModel);
      when(
        () => remoteDataSource.getMovieDetails(tMovieId),
      ).thenAnswer((_) async => tMovieDetailsModel);

      await repository.getMovieDetails(tMovieId);
      await repository.getMovieDetails(tMovieId, forceRefresh: true);

      verify(() => remoteDataSource.getMovieDetails(tMovieId)).called(1);
    });

    test('returns NetworkFailure when offline and cache is empty', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);

      final result = await repository.getMovieDetails(tMovieId);

      expect(result.isError, isTrue);
      expect(result.failureOrNull, isA<NetworkFailure>());
      verifyNever(() => remoteDataSource.getMovieDetails(any()));
    });

    test('maps DioException error Failure cleanly', () async {
      when(() => remoteDataSource.getMovieDetails(tMovieId)).thenThrow(
        DioException(
          requestOptions: RequestOptions(
            path: ApiConstants.movieDetails(tMovieId),
          ),
          error: const TimeoutFailure(),
        ),
      );

      final result = await repository.getMovieDetails(tMovieId);

      expect(result.isError, isTrue);
      expect(result.failureOrNull, isA<TimeoutFailure>());
    });
  });

  group('favorites', () {
    test('delegates getFavoriteMovieIds and saveFavoriteMovieIds', () async {
      when(() => localDataSource.getFavoriteMovieIds()).thenReturn({tMovieId});
      when(
        () => localDataSource.saveFavoriteMovieIds(any()),
      ).thenAnswer((_) async {});

      expect(repository.getFavoriteMovieIds(), {tMovieId});
      await repository.saveFavoriteMovieIds({tMovieId, 99});

      verify(
        () => localDataSource.saveFavoriteMovieIds({tMovieId, 99}),
      ).called(1);
    });
  });
}
