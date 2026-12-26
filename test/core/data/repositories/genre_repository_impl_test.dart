import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/data/datasource/genre_local_data_source.dart';
import 'package:popular_movies/core/data/datasource/genre_remote_data_source.dart';
import 'package:popular_movies/core/data/models/genre_model.dart';
import 'package:popular_movies/core/data/repositories/genre_repository_impl.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/storage/app_preference.dart';

class MockGenreRemoteDataSource extends Mock implements GenreRemoteDataSource {}

class MockGenreLocalDataSource extends Mock implements GenreLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

class MockAppPreferences extends Mock implements AppPreferences {}

void main() {
  late MockGenreRemoteDataSource remoteDataSource;
  late MockGenreLocalDataSource localDataSource;
  late MockNetworkInfo networkInfo;
  late MockAppPreferences appPreferences;
  late GenreRepositoryImpl repository;

  const tMovieGenreModels = [
    GenreModel(id: 28, name: 'Action'),
    GenreModel(id: 18, name: 'Drama'),
  ];

  const tTvGenreModels = [GenreModel(id: 10765, name: 'Sci-Fi & Fantasy')];

  setUpAll(() {
    registerFallbackValue(MediaType.movie);
  });

  setUp(() {
    remoteDataSource = MockGenreRemoteDataSource();
    localDataSource = MockGenreLocalDataSource();
    networkInfo = MockNetworkInfo();
    appPreferences = MockAppPreferences();
    repository = GenreRepositoryImpl(
      remoteDataSource,
      localDataSource,
      networkInfo,
      appPreferences,
    );

    when(() => appPreferences.getAppLanguage()).thenReturn('en');
    when(() => networkInfo.isConnected).thenAnswer((_) async => true);
    when(() => localDataSource.getCachedGenres(any())).thenReturn(const []);
    when(
      () => localDataSource.cacheGenres(any(), any()),
    ).thenAnswer((_) async {});
  });

  test('returns local cached genres without calling remote', () async {
    when(
      () => localDataSource.getCachedGenres(MediaType.movie),
    ).thenReturn(tMovieGenreModels);

    final result = await repository.getGenres(MediaType.movie);

    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull, const [
      Genre(id: 28, name: 'Action'),
      Genre(id: 18, name: 'Drama'),
    ]);
    verifyNever(() => remoteDataSource.getGenres(any()));
    verifyNever(() => networkInfo.isConnected);
  });

  test(
    'fetches movie and TV genres independently and caches locally',
    () async {
      when(
        () => remoteDataSource.getGenres(MediaType.movie),
      ).thenAnswer((_) async => tMovieGenreModels);
      when(
        () => remoteDataSource.getGenres(MediaType.tv),
      ).thenAnswer((_) async => tTvGenreModels);

      final movieFirst = await repository.getGenres(MediaType.movie);
      final movieSecond = await repository.getGenres(MediaType.movie);
      final tvMap = await repository.resolveGenreMapBestEffort(MediaType.tv);

      expect(movieFirst.isSuccess, isTrue);
      expect(movieSecond.valueOrNull, movieFirst.valueOrNull);
      expect(tvMap, const {10765: Genre(id: 10765, name: 'Sci-Fi & Fantasy')});
      verify(() => remoteDataSource.getGenres(MediaType.movie)).called(1);
      verify(() => remoteDataSource.getGenres(MediaType.tv)).called(1);
      verify(
        () => localDataSource.cacheGenres(MediaType.movie, tMovieGenreModels),
      ).called(1);
      verify(
        () => localDataSource.cacheGenres(MediaType.tv, tTvGenreModels),
      ).called(1);
    },
  );

  test('forceRefresh bypasses memory and local cache', () async {
    when(
      () => localDataSource.getCachedGenres(MediaType.movie),
    ).thenReturn(tMovieGenreModels);
    when(
      () => remoteDataSource.getGenres(MediaType.movie),
    ).thenAnswer((_) async => tMovieGenreModels);

    await repository.getGenres(MediaType.movie);
    await repository.getGenres(MediaType.movie, forceRefresh: true);

    verify(() => remoteDataSource.getGenres(MediaType.movie)).called(1);
  });

  test('returns NetworkFailure when offline and cache is empty', () async {
    when(() => networkInfo.isConnected).thenAnswer((_) async => false);

    final result = await repository.getGenres(MediaType.movie);
    final bestEffortMap = await repository.resolveGenreMapBestEffort(
      MediaType.movie,
    );

    expect(result.isError, isTrue);
    expect(result.failureOrNull, isA<NetworkFailure>());
    expect(bestEffortMap, isEmpty);
  });
}
