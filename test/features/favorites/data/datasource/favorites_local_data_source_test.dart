import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/features/favorites/data/datasource/favorites_local_data_source.dart';
import 'package:popular_movies/features/favorites/data/models/favorite_media_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory tempDir;
  late Box<FavoriteMediaModel> box;
  late SharedPreferences prefs;
  late FavoritesLocalDataSourceImpl dataSource;

  const tMovieModel = FavoriteMediaModel(
    id: 11,
    mediaType: 'movie',
    title: 'Star Wars',
    overview: 'A long time ago in a galaxy far, far away.',
    posterUrl: 'https://image.tmdb.org/t/p/w500/poster.jpg',
    backdropUrl: 'https://image.tmdb.org/t/p/w500/backdrop.jpg',
    releaseDate: '1977-05-25',
    voteAverage: 8.2,
    voteCount: 20100,
    genreIds: [12, 878],
    resolvedGenreIds: [12, 878],
    resolvedGenreNames: ['Adventure', 'Sci-Fi'],
    originalLanguage: 'en',
    runtimeMinutes: 121,
    savedAtMillis: 1000,
    languageCode: 'en',
  );

  const tTvModel = FavoriteMediaModel(
    id: 11,
    mediaType: 'tv',
    title: 'Severance',
    overview: 'Mark leads a team of office workers.',
    posterUrl: 'https://image.tmdb.org/t/p/w500/tv_poster.jpg',
    releaseDate: '2022-02-18',
    voteAverage: 8.7,
    voteCount: 4200,
    genreIds: [18, 9648],
    resolvedGenreIds: [18, 9648],
    resolvedGenreNames: ['Drama', 'Mystery'],
    originalLanguage: 'en',
    runtimeMinutes: 50,
    seasonsCount: 2,
    savedAtMillis: 2000,
    languageCode: 'en',
  );

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('favorites_hive_test_');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(FavoriteMediaModelAdapter.typeIdValue)) {
      Hive.registerAdapter(FavoriteMediaModelAdapter());
    }
    box = await Hive.openBox<FavoriteMediaModel>('test_favorites_box');
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    dataSource = FavoritesLocalDataSourceImpl(box, prefs);
  });

  tearDown(() async {
    dataSource.dispose();
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('TypeAdapter round-trips all fields accurately', () async {
    await box.put(tTvModel.key, tTvModel);
    await box.close();

    box = await Hive.openBox<FavoriteMediaModel>('test_favorites_box');
    final restored = box.get(tTvModel.key);

    expect(restored, tTvModel);
  });

  test('stores movie and TV show with the same numeric ID without collision', () async {
    await dataSource.saveFavorite(tMovieModel);
    await dataSource.saveFavorite(tTvModel);

    final movies = dataSource.getFavorites(mediaType: MediaType.movie);
    final tvShows = dataSource.getFavorites(mediaType: MediaType.tv);

    expect(movies, [tMovieModel]);
    expect(tvShows, [tTvModel]);
    expect(dataSource.getFavoriteIds(MediaType.movie), {11});
    expect(dataSource.getFavoriteIds(MediaType.tv), {11});
  });

  test('orders favorites by savedAtMillis descending', () async {
    const older = FavoriteMediaModel(
      id: 1,
      mediaType: 'movie',
      title: 'Older',
      savedAtMillis: 100,
    );
    const newer = FavoriteMediaModel(
      id: 2,
      mediaType: 'movie',
      title: 'Newer',
      savedAtMillis: 500,
    );

    await dataSource.saveFavorite(older);
    await dataSource.saveFavorite(newer);

    expect(
      dataSource.getFavorites(mediaType: MediaType.movie).map((e) => e.id),
      [2, 1],
    );
  });

  test('removes favorite and updates reactive watchChanges stream', () async {
    final events = <void>[];
    final sub = dataSource.watchChanges().listen(events.add);
    addTearDown(sub.cancel);

    await dataSource.saveFavorite(tMovieModel);
    await dataSource.removeFavorite(MediaType.movie, tMovieModel.id);
    await Future<void>.delayed(Duration.zero);

    expect(dataSource.getFavorites(mediaType: MediaType.movie), isEmpty);
    expect(dataSource.getFavoriteIds(MediaType.movie), isEmpty);
    expect(events, isNotEmpty);
  });

  test('migrates legacy SharedPreferences IDs and pre-fills from cached details JSON', () async {
    await prefs.setStringList(AppConstants.prefsKeyFavoriteMovieIds, ['11', '99']);
    await prefs.setString(
      '${AppConstants.prefsKeyMovieDetailsPrefix}en_11',
      jsonEncode({
        'id': 11,
        'title': 'Star Wars',
        'overview': 'Cached overview',
        'poster_path': '/poster.jpg',
        'release_date': '1977-05-25',
        'vote_average': 8.2,
        'vote_count': 20100,
        'runtime': 121,
        'original_language': 'en',
        'genres': [
          {'id': 12, 'name': 'Adventure'},
        ],
      }),
    );

    await dataSource.migrateLegacyFavoritesIfNeeded();

    final movie11 = dataSource.getFavorite(MediaType.movie, 11);
    final movie99 = dataSource.getFavorite(MediaType.movie, 99);

    expect(movie11, isNotNull);
    expect(movie11!.title, 'Star Wars');
    expect(movie11.runtimeMinutes, 121);
    expect(movie11.resolvedGenreNames, ['Adventure']);
    expect(movie99, isNotNull);
    expect(movie99!.title, isEmpty);
  });

  test('suppresses reads when cleanupPending is true', () async {
    await dataSource.saveFavorite(tMovieModel);
    await prefs.setBool(AppConstants.prefsKeyCleanupPending, true);

    expect(dataSource.getFavorites(), isEmpty);
    expect(dataSource.getFavoriteIds(MediaType.movie), isEmpty);
    expect(dataSource.getFavorite(MediaType.movie, 11), isNull);
  });

  test('clearAll clears Hive box and legacy SharedPreferences keys for active owner only', () async {
    await prefs.setString(AppConstants.prefsKeyFavoritesOwner, 'account_123');
    await dataSource.saveFavorite(tMovieModel);
    await prefs.setString(AppConstants.prefsKeyFavoritesOwner, 'guest');
    await dataSource.saveFavorite(tTvModel);

    await dataSource.clearAll();

    expect(dataSource.getFavorites(), isEmpty);
    await prefs.setString(AppConstants.prefsKeyFavoritesOwner, 'account_123');
    expect(dataSource.getFavorites().map((e) => e.id), [tMovieModel.id]);
  });

  test('isolates favorites between signed-in account and guest and restores on re-login', () async {
    await prefs.setString(AppConstants.prefsKeyFavoritesOwner, 'account_123');
    await dataSource.saveFavorite(tMovieModel);
    expect(dataSource.getFavorites(mediaType: MediaType.movie), hasLength(1));

    await prefs.setString(AppConstants.prefsKeyFavoritesOwner, 'guest');
    expect(dataSource.getFavorites(mediaType: MediaType.movie), isEmpty);
    expect(dataSource.getFavoriteIds(MediaType.movie), isEmpty);

    await dataSource.saveFavorite(tTvModel);
    expect(dataSource.getFavorites(mediaType: MediaType.tv), hasLength(1));

    await prefs.setString(AppConstants.prefsKeyFavoritesOwner, 'account_123');
    expect(dataSource.getFavorites(mediaType: MediaType.movie), hasLength(1));
    expect(dataSource.getFavorites(mediaType: MediaType.tv), isEmpty);
  });
}
