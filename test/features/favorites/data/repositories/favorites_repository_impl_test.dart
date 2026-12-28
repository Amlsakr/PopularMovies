import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/repositories/genre_repository.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/features/favorites/data/datasource/favorites_local_data_source.dart';
import 'package:popular_movies/features/favorites/data/models/favorite_media_model.dart';
import 'package:popular_movies/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:popular_movies/features/movie_details/domain/entities/movie_details.dart';
import 'package:popular_movies/features/movie_details/domain/repositories/movie_details_repository.dart';
import 'package:popular_movies/features/tv_show_details/domain/entities/tv_show_details.dart';
import 'package:popular_movies/features/tv_show_details/domain/repositories/tv_show_details_repository.dart';

class _MockFavoritesLocalDataSource extends Mock
    implements FavoritesLocalDataSource {}

class _MockMovieDetailsRepository extends Mock
    implements MovieDetailsRepository {}

class _MockTvShowDetailsRepository extends Mock
    implements TvShowDetailsRepository {}

class _MockGenreRepository extends Mock implements GenreRepository {}

class _MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late _MockFavoritesLocalDataSource localDataSource;
  late _MockMovieDetailsRepository movieDetailsRepository;
  late _MockTvShowDetailsRepository tvShowDetailsRepository;
  late _MockGenreRepository genreRepository;
  late _MockNetworkInfo networkInfo;
  late FavoritesRepositoryImpl repository;

  const tCompleteMovie = FavoriteMediaModel(
    id: 11,
    mediaType: 'movie',
    title: 'Star Wars',
    overview: 'Classic space opera',
    runtimeMinutes: 121,
    savedAtMillis: 1000,
    languageCode: 'en',
  );

  const tIncompleteMovie = FavoriteMediaModel(
    id: 12,
    mediaType: 'movie',
    title: 'Nightfall',
    overview: 'Thriller',
    savedAtMillis: 2000,
    languageCode: 'en',
  );

  const tMovieDetails = MovieDetails(
    id: 12,
    title: 'Nightfall',
    overview: 'Full thriller overview',
    runtime: 114,
    releaseDate: '2024-03-10',
    voteAverage: 8.4,
    voteCount: 1500,
    originalLanguage: 'en',
    genres: [Genre(id: 53, name: 'Thriller')],
  );

  const tIncompleteTv = FavoriteMediaModel(
    id: 200,
    mediaType: 'tv',
    title: 'Severance',
    genreIds: [18],
    savedAtMillis: 3000,
    languageCode: 'en',
  );

  const tTvDetails = TvShowDetails(
    id: 200,
    name: 'Severance',
    overview: 'Full TV overview',
    firstAirDate: '2022-02-18',
    episodeRunTime: [50],
    numberOfSeasons: 2,
    voteAverage: 8.7,
    voteCount: 4200,
    originalLanguage: 'en',
    genres: [Genre(id: 18, name: 'Drama')],
  );

  setUpAll(() {
    registerFallbackValue(
      const FavoriteMediaModel(
        id: 0,
        mediaType: 'movie',
        title: '',
        savedAtMillis: 0,
      ),
    );
  });

  setUp(() {
    localDataSource = _MockFavoritesLocalDataSource();
    movieDetailsRepository = _MockMovieDetailsRepository();
    tvShowDetailsRepository = _MockTvShowDetailsRepository();
    genreRepository = _MockGenreRepository();
    networkInfo = _MockNetworkInfo();

    when(() => localDataSource.language).thenReturn('en');
    when(
      () => localDataSource.migrateLegacyFavoritesIfNeeded(),
    ).thenAnswer((_) async {});
    when(() => localDataSource.saveFavorite(any())).thenAnswer((_) async {});
    when(() => networkInfo.isConnected).thenAnswer((_) async => true);

    repository = FavoritesRepositoryImpl(
      localDataSource,
      movieDetailsRepository,
      tvShowDetailsRepository,
      genreRepository,
      networkInfo,
    );
  });

  test('hydrateFavorites skips remote calls when metadata is complete and language matches', () async {
    when(
      () => localDataSource.getFavorites(mediaType: MediaType.movie),
    ).thenReturn([tCompleteMovie]);

    final result = await repository.hydrateFavorites(MediaType.movie);

    expect(result.single.id, 11);
    verifyNever(
      () => movieDetailsRepository.getMovieDetails(
        any(),
        forceRefresh: any(named: 'forceRefresh'),
      ),
    );
  });

  test('hydrateFavorites enriches movie missing runtime and preserves savedAt', () async {
    when(
      () => localDataSource.getFavorites(mediaType: MediaType.movie),
    ).thenReturn([tIncompleteMovie]);
    when(
      () => movieDetailsRepository.getMovieDetails(12, forceRefresh: false),
    ).thenAnswer((_) async => const Result.success(tMovieDetails));

    await repository.hydrateFavorites(MediaType.movie);

    final captured = verify(
      () => localDataSource.saveFavorite(captureAny()),
    ).captured.single as FavoriteMediaModel;
    expect(captured.id, 12);
    expect(captured.runtimeMinutes, 114);
    expect(captured.savedAtMillis, tIncompleteMovie.savedAtMillis);
    expect(captured.resolvedGenreNames, ['Thriller']);
  });

  test('hydrateFavorites enriches TV show genres locally and details remotely', () async {
    when(
      () => localDataSource.getFavorites(mediaType: MediaType.tv),
    ).thenReturn([tIncompleteTv]);
    when(
      () => genreRepository.resolveGenreMapBestEffort(MediaType.tv),
    ).thenAnswer((_) async => const {18: Genre(id: 18, name: 'Drama')});
    when(
      () => tvShowDetailsRepository.getTvShowDetails(200, forceRefresh: false),
    ).thenAnswer((_) async => const Result.success(tTvDetails));

    await repository.hydrateFavorites(MediaType.tv);

    verify(() => genreRepository.resolveGenreMapBestEffort(MediaType.tv))
        .called(1);
    verify(
      () => tvShowDetailsRepository.getTvShowDetails(200, forceRefresh: false),
    ).called(1);
    verify(() => localDataSource.saveFavorite(any())).called(2);
  });

  test('hydrateFavorites returns existing local items when offline', () async {
    when(
      () => localDataSource.getFavorites(mediaType: MediaType.movie),
    ).thenReturn([tIncompleteMovie]);
    when(() => networkInfo.isConnected).thenAnswer((_) async => false);

    final result = await repository.hydrateFavorites(MediaType.movie);

    expect(result.single.id, 12);
    verifyNever(
      () => movieDetailsRepository.getMovieDetails(
        any(),
        forceRefresh: any(named: 'forceRefresh'),
      ),
    );
  });

  test('hydrateFavorites retains existing snapshot on partial failure', () async {
    when(
      () => localDataSource.getFavorites(mediaType: MediaType.movie),
    ).thenReturn([tIncompleteMovie]);
    when(
      () => movieDetailsRepository.getMovieDetails(12, forceRefresh: false),
    ).thenAnswer((_) async => const Result.error(NetworkFailure()));

    final result = await repository.hydrateFavorites(MediaType.movie);

    expect(result.single.id, 12);
    verifyNever(() => localDataSource.saveFavorite(any()));
  });
}
