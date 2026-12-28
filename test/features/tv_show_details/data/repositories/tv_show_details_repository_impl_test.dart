import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/features/favorites/data/datasource/favorites_local_data_source.dart';
import 'package:popular_movies/features/tv_show_details/data/datasource/tv_show_details_local_data_source.dart';
import 'package:popular_movies/features/tv_show_details/data/datasource/tv_show_details_remote_data_source.dart';
import 'package:popular_movies/features/tv_show_details/data/mappers/tv_show_details_mappers.dart';
import 'package:popular_movies/features/tv_show_details/data/models/tv_show_details_model.dart';
import 'package:popular_movies/features/tv_show_details/data/repositories/tv_show_details_repository_impl.dart';
import 'package:popular_movies/features/tv_show_details/domain/entities/tv_show_details.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockTvShowDetailsRemoteDataSource extends Mock
    implements TvShowDetailsRemoteDataSource {}

class MockTvShowDetailsLocalDataSource extends Mock
    implements TvShowDetailsLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

class MockFavoritesLocalDataSource extends Mock
    implements FavoritesLocalDataSource {}

void main() {
  late MockTvShowDetailsRemoteDataSource remoteDataSource;
  late MockTvShowDetailsLocalDataSource localDataSource;
  late MockNetworkInfo networkInfo;
  late DateTime fakeNow;
  late TvShowDetailsRepositoryImpl repository;

  const tTvId = 202250;

  final tDirtyLinenJson = <String, dynamic>{
    'adult': false,
    'backdrop_path': '/mAJ84W6I8I272Da87qplS2Dp9ST.jpg',
    'created_by': [
      {
        'id': 1262761,
        'credit_id': '6447f632c51acd0566a945a3',
        'name': 'Onat Diaz',
        'original_name': 'Onat Diaz',
        'gender': 0,
        'profile_path': null,
      },
    ],
    'episode_run_time': [30],
    'first_air_date': '2023-01-23',
    'genres': [
      {'id': 18, 'name': 'Drama'},
      {'id': 9648, 'name': 'Mystery'},
    ],
    'homepage': '',
    'id': 202250,
    'in_production': false,
    'languages': ['tl', 'en'],
    'last_air_date': '2023-08-25',
    'last_episode_to_air': {
      'id': 4610502,
      'name': 'Explosive Ending',
      'overview':
          "Aidan rushes to save Leona from Alexa's vengeful wrath, until he learns the horrifying truth about Olivia's death.",
      'vote_average': 0,
      'vote_count': 0,
      'air_date': '2023-08-25',
      'episode_number': 80,
      'episode_type': 'finale',
      'production_code': '',
      'runtime': 38,
      'season_number': 2,
      'show_id': 202250,
      'still_path': '/74ernbIup6QEcO5doigqeWwFW0L.jpg',
    },
    'name': 'Dirty Linen',
    'next_episode_to_air': null,
    'networks': [
      {
        'id': 42,
        'logo_path': '/gVinXXdpdbLHuXTUUfx4R9PyuPB.png',
        'name': 'TV5',
        'origin_country': 'PH',
      },
      {
        'id': 3920,
        'logo_path': '/eK7hBqDuNwvHqBoWtVgCdNIehsU.png',
        'name': 'Kapamilya Channel',
        'origin_country': 'PH',
      },
    ],
    'number_of_episodes': 153,
    'number_of_seasons': 2,
    'origin_country': ['PH'],
    'original_language': 'tl',
    'original_name': 'Dirty Linen',
    'overview':
        'To exact vengeance, a young woman infiltrates the household of an influential family as a housemaid to expose their dirty secrets. However, love will get in the way of her revenge plot.',
    'popularity': 20.9456,
    'poster_path': '/fiK3u7oQb2Nsi2kuR73RRyIIGDD.jpg',
    'production_companies': [
      {
        'id': 80844,
        'logo_path': '/8IA6wf02ZLZNGZKHVLhn35Vxt1F.png',
        'name': 'Dreamscape Entertainment Television',
        'origin_country': 'PH',
      },
      {
        'id': 162722,
        'logo_path': '/swtFEO24EIzf85ZpzwmKlWveHUL.png',
        'name': 'ABS-CBN Studios',
        'origin_country': 'PH',
      },
    ],
    'production_countries': [
      {'iso_3166_1': 'PH', 'name': 'Philippines'},
    ],
    'seasons': [
      {
        'air_date': '2023-01-23',
        'episode_count': 73,
        'id': 294181,
        'name': 'Season 1',
        'overview': '',
        'poster_path': '/pVBxYfshGajQ600OKv8K4y8TI0K.jpg',
        'season_number': 1,
        'vote_average': 8.5,
      },
      {
        'air_date': '2023-05-08',
        'episode_count': 80,
        'id': 338907,
        'name': 'Season 2',
        'overview': '',
        'poster_path': '/8o5v2GwX7ko0q3Vq5BXTt3WFfZo.jpg',
        'season_number': 2,
        'vote_average': 0,
      },
    ],
    'softcore': false,
    'spoken_languages': [
      {'english_name': 'Tagalog', 'iso_639_1': 'tl', 'name': ''},
      {'english_name': 'English', 'iso_639_1': 'en', 'name': 'English'},
    ],
    'status': 'Ended',
    'tagline': '',
    'type': 'Scripted',
    'vote_average': 6.6,
    'vote_count': 107,
  };

  const tTvShowDetailsModel = TvShowDetailsModel(
    id: tTvId,
    name: 'Dirty Linen',
    originalName: 'Dirty Linen',
    overview: 'To exact vengeance, a young woman infiltrates a household.',
    backdropPath: '/mAJ84W6I8I272Da87qplS2Dp9ST.jpg',
    posterPath: '/fiK3u7oQb2Nsi2kuR73RRyIIGDD.jpg',
    firstAirDate: '2023-01-23',
    lastAirDate: '2023-08-25',
    episodeRunTime: [30],
    numberOfSeasons: 2,
    numberOfEpisodes: 153,
    status: 'Ended',
    type: 'Scripted',
    tagline: '',
    homepage: '',
    voteAverage: 6.6,
    voteCount: 107,
    popularity: 20.9456,
    originalLanguage: 'tl',
    languages: ['tl', 'en'],
    originCountry: ['PH'],
    genres: [
      GenreModel(id: 18, name: 'Drama'),
      GenreModel(id: 9648, name: 'Mystery'),
    ],
    createdBy: [
      TvCreatorModel(
        id: 1262761,
        creditId: '6447f632c51acd0566a945a3',
        name: 'Onat Diaz',
        originalName: 'Onat Diaz',
      ),
    ],
    networks: [
      TvNetworkModel(
        id: 42,
        logoPath: '/gVinXXdpdbLHuXTUUfx4R9PyuPB.png',
        name: 'TV5',
        originCountry: 'PH',
      ),
    ],
    productionCompanies: [
      ProductionCompanyModel(
        id: 80844,
        logoPath: '/8IA6wf02ZLZNGZKHVLhn35Vxt1F.png',
        name: 'Dreamscape Entertainment Television',
        originCountry: 'PH',
      ),
    ],
    spokenLanguages: [
      SpokenLanguageModel(englishName: 'Tagalog', iso6391: 'tl', name: ''),
      SpokenLanguageModel(
        englishName: 'English',
        iso6391: 'en',
        name: 'English',
      ),
    ],
  );

  setUpAll(() {
    registerFallbackValue(tTvShowDetailsModel);
  });

  setUp(() {
    remoteDataSource = MockTvShowDetailsRemoteDataSource();
    localDataSource = MockTvShowDetailsLocalDataSource();
    when(() => localDataSource.language).thenReturn('en');
    networkInfo = MockNetworkInfo();
    fakeNow = DateTime(2026, 12, 21, 12);
    repository = TvShowDetailsRepositoryImpl.withClock(
      remoteDataSource,
      localDataSource,
      networkInfo,
      () => fakeNow,
    );

    when(() => networkInfo.isConnected).thenAnswer((_) async => true);
    when(() => localDataSource.getCachedTvShowDetails(any())).thenReturn(null);
    when(
      () => localDataSource.getCachedTvShowDetailsTimestamp(any()),
    ).thenAnswer((_) => fakeNow);
    when(
      () => localDataSource.cacheTvShowDetails(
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
    final local = TvShowDetailsLocalDataSourceImpl(prefs, mockFavorites);
    final repo = TvShowDetailsRepositoryImpl.withClock(
      remoteDataSource,
      local,
      networkInfo,
      () => fakeNow,
    );
    when(
      () => remoteDataSource.getTvShowDetails(tTvId),
    ).thenAnswer((_) async => tTvShowDetailsModel);
    await repo.getTvShowDetails(tTvId);
    expect(local.getCachedTvShowDetails(tTvId), isNotNull);
    await prefs.setString(AppConstants.prefsKeyLang, 'ar');
    expect(local.getCachedTvShowDetails(tTvId), isNull);
    expect(local.getCachedTvShowDetailsTimestamp(tTvId), isNull);
    await repo.getTvShowDetails(tTvId);
    await prefs.setString(AppConstants.prefsKeyLang, 'en');
    await repo.getTvShowDetails(tTvId);
    verify(() => remoteDataSource.getTvShowDetails(tTvId)).called(2);
  });
  group('TvShowDetailsModel JSON serialization & mapping', () {
    test('parses TMDB TV show details payload accurately and round-trips', () {
      final parsed = TvShowDetailsModel.fromJson(tDirtyLinenJson);

      expect(parsed.id, 202250);
      expect(parsed.name, 'Dirty Linen');
      expect(parsed.episodeRunTime, [30]);
      expect(parsed.numberOfSeasons, 2);
      expect(parsed.numberOfEpisodes, 153);
      expect(parsed.genres, hasLength(2));
      expect(parsed.createdBy, hasLength(1));
      expect(parsed.networks, hasLength(2));
      expect(parsed.seasons, hasLength(2));
      expect(parsed.lastEpisodeToAir?.name, 'Explosive Ending');
      expect(parsed.nextEpisodeToAir, isNull);
      expect(parsed.voteAverage, 6.6);
      expect(parsed.voteCount, 107);

      final roundTrip = TvShowDetailsModel.fromJson(parsed.toJson());
      expect(roundTrip, parsed);

      final entity = parsed.toEntity();
      expect(entity.homepage, isNull);
      expect(entity.firstAirYear, '2023');
      expect(entity.primaryEpisodeRuntime, 30);
      expect(
        entity.posterUrl,
        '${ApiConstants.imageBaseUrl}/fiK3u7oQb2Nsi2kuR73RRyIIGDD.jpg',
      );
      expect(
        entity.backdropUrl,
        '${ApiConstants.imageBaseUrl}/mAJ84W6I8I272Da87qplS2Dp9ST.jpg',
      );
    });

    test('falls back to originalName and lastEpisode runtime safely', () {
      const fallbackModel = TvShowDetailsModel(
        id: 88,
        name: '   ',
        originalName: 'La Casa de Papel',
        episodeRunTime: [],
        lastEpisodeToAir: TvEpisodeSummaryModel(
          id: 1,
          name: 'Finale',
          runtime: 52,
        ),
      );

      final entity = fallbackModel.toEntity();
      expect(entity.name, 'La Casa de Papel');
      expect(entity.primaryEpisodeRuntime, 52);
    });

    test(
      'maps missing name and originalName to empty string and sanitizes stats',
      () {
        const missingModel = TvShowDetailsModel(
          id: 12,
          name: '   ',
          originalName: '',
          voteAverage: double.nan,
          voteCount: -5,
        );

        final entity = missingModel.toEntity();
        expect(entity.name, isEmpty);
        expect(entity.voteAverage, 0.0);
        expect(entity.voteCount, 0);
      },
    );

    test('firstAirYear validates 4-digit year prefix safely', () {
      const malformed = TvShowDetails(
        id: 99,
        name: 'Unknown Show',
        firstAirDate: 'TBD',
      );
      expect(malformed.firstAirYear, isNull);
    });
  });

  group('TvShowDetailsLocalDataSource corruption safety', () {
    test(
      'returns null / empty sets instead of throwing on corrupted preferences',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          '${AppConstants.prefsKeyTvShowDetailsPrefix}en_$tTvId': 12345,
          AppConstants.prefsKeyFavoriteTvShowIds: 'not-a-list',
          AppConstants.prefsKeyWatchlistTvShowIds: 999,
        });
        final prefs = await SharedPreferences.getInstance();
        final mockFavorites = MockFavoritesLocalDataSource();
        when(() => mockFavorites.getFavoriteIds(MediaType.tv))
            .thenReturn(const {});
        final realLocal = TvShowDetailsLocalDataSourceImpl(prefs, mockFavorites);

        expect(realLocal.getCachedTvShowDetails(tTvId), isNull);
        expect(realLocal.getCachedTvShowDetailsTimestamp(tTvId), isNull);
        expect(realLocal.getFavoriteTvShowIds(), isEmpty);
        expect(realLocal.getWatchlistTvShowIds(), isEmpty);
      },
    );
  });

  group('getTvShowDetails', () {
    test(
      'returns fresh local cached TV show details without calling remote',
      () async {
        when(
          () => localDataSource.getCachedTvShowDetails(tTvId),
        ).thenReturn(tTvShowDetailsModel);
        when(
          () => localDataSource.getCachedTvShowDetailsTimestamp(tTvId),
        ).thenReturn(fakeNow.subtract(const Duration(minutes: 10)));

        final result = await repository.getTvShowDetails(tTvId);

        expect(result.isSuccess, isTrue);
        final details = result.valueOrNull!;
        expect(details.id, tTvId);
        expect(details.name, 'Dirty Linen');
        expect(details.firstAirYear, '2023');
        verifyNever(() => remoteDataSource.getTvShowDetails(any()));
        verifyNever(() => networkInfo.isConnected);
      },
    );

    test(
      'refreshes from remote when local cache exceeds TTL while online',
      () async {
        const refreshedModel = TvShowDetailsModel(
          id: tTvId,
          name: 'Dirty Linen',
          voteAverage: 7.2,
          voteCount: 240,
        );
        when(
          () => localDataSource.getCachedTvShowDetails(tTvId),
        ).thenReturn(tTvShowDetailsModel);
        when(
          () => localDataSource.getCachedTvShowDetailsTimestamp(tTvId),
        ).thenReturn(fakeNow.subtract(const Duration(minutes: 45)));
        when(
          () => remoteDataSource.getTvShowDetails(tTvId),
        ).thenAnswer((_) async => refreshedModel);

        final result = await repository.getTvShowDetails(tTvId);

        expect(result.isSuccess, isTrue);
        expect(result.valueOrNull!.voteCount, 240);
        verify(() => remoteDataSource.getTvShowDetails(tTvId)).called(1);
      },
    );

    test(
      'falls back to expired local cache when offline instead of failing',
      () async {
        when(
          () => localDataSource.getCachedTvShowDetails(tTvId),
        ).thenReturn(tTvShowDetailsModel);
        when(
          () => localDataSource.getCachedTvShowDetailsTimestamp(tTvId),
        ).thenReturn(fakeNow.subtract(const Duration(hours: 3)));
        when(() => networkInfo.isConnected).thenAnswer((_) async => false);

        final result = await repository.getTvShowDetails(tTvId);

        expect(result.isSuccess, isTrue);
        expect(result.valueOrNull!.name, 'Dirty Linen');
        verifyNever(() => remoteDataSource.getTvShowDetails(any()));
      },
    );

    test(
      'fetches from remote and writes to local cache when cache is empty',
      () async {
        when(
          () => remoteDataSource.getTvShowDetails(tTvId),
        ).thenAnswer((_) async => tTvShowDetailsModel);

        final first = await repository.getTvShowDetails(tTvId);
        final second = await repository.getTvShowDetails(tTvId);

        expect(first.isSuccess, isTrue);
        expect(second.valueOrNull, first.valueOrNull);
        verify(() => remoteDataSource.getTvShowDetails(tTvId)).called(1);
        verify(
          () => localDataSource.cacheTvShowDetails(
            tTvId,
            tTvShowDetailsModel,
            cachedAt: fakeNow,
          ),
        ).called(1);
      },
    );

    test(
      'caps in-memory cache at tvShowDetailsMemoryCacheMaxEntries',
      () async {
        when(() => remoteDataSource.getTvShowDetails(any())).thenAnswer((
          invocation,
        ) async {
          final id = invocation.positionalArguments.first as int;
          return TvShowDetailsModel(id: id, name: 'Show $id');
        });

        final totalToInsert =
            AppConstants.tvShowDetailsMemoryCacheMaxEntries + 5;
        for (var id = 1; id <= totalToInsert; id++) {
          await repository.getTvShowDetails(id);
        }

        expect(
          repository.memoryCacheSize,
          AppConstants.tvShowDetailsMemoryCacheMaxEntries,
        );
      },
    );

    test('forceRefresh bypasses memory and local cache', () async {
      when(
        () => localDataSource.getCachedTvShowDetails(tTvId),
      ).thenReturn(tTvShowDetailsModel);
      when(
        () => remoteDataSource.getTvShowDetails(tTvId),
      ).thenAnswer((_) async => tTvShowDetailsModel);

      await repository.getTvShowDetails(tTvId);
      await repository.getTvShowDetails(tTvId, forceRefresh: true);

      verify(() => remoteDataSource.getTvShowDetails(tTvId)).called(1);
    });

    test('returns NetworkFailure when offline and cache is empty', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);

      final result = await repository.getTvShowDetails(tTvId);

      expect(result.isError, isTrue);
      expect(result.failureOrNull, isA<NetworkFailure>());
      verifyNever(() => remoteDataSource.getTvShowDetails(any()));
    });

    test('maps DioException error Failure cleanly', () async {
      when(() => remoteDataSource.getTvShowDetails(tTvId)).thenThrow(
        DioException(
          requestOptions: RequestOptions(
            path: ApiConstants.tvShowDetails(tTvId),
          ),
          error: const TimeoutFailure(),
        ),
      );

      final result = await repository.getTvShowDetails(tTvId);

      expect(result.isError, isTrue);
      expect(result.failureOrNull, isA<TimeoutFailure>());
    });
  });

  group('favorites and watchlist persistence', () {
    test('delegates favorite and watchlist ID getters and setters', () async {
      when(() => localDataSource.getFavoriteTvShowIds()).thenReturn({tTvId});
      when(
        () => localDataSource.saveFavoriteTvShowIds(any()),
      ).thenAnswer((_) async {});
      when(() => localDataSource.getWatchlistTvShowIds()).thenReturn({tTvId});
      when(
        () => localDataSource.saveWatchlistTvShowIds(any()),
      ).thenAnswer((_) async {});

      expect(repository.getFavoriteTvShowIds(), {tTvId});
      expect(repository.getWatchlistTvShowIds(), {tTvId});

      await repository.saveFavoriteTvShowIds({tTvId, 7});
      await repository.saveWatchlistTvShowIds({tTvId, 8});

      verify(() => localDataSource.saveFavoriteTvShowIds({tTvId, 7})).called(1);
      verify(
        () => localDataSource.saveWatchlistTvShowIds({tTvId, 8}),
      ).called(1);
    });
  });
}
