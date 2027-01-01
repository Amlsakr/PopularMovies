import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/error/failure.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/secure_storage.dart';
import 'package:popular_movies/features/favorites/data/datasource/favorites_remote_data_source.dart';
import 'package:popular_movies/features/favorites/data/services/favorites_remote_sync.dart';

class _MockFavoritesRemoteDataSource extends Mock
    implements FavoritesRemoteDataSource {}

class _MockSecureStorage extends Mock implements SecureStorage {}

class _MockAppPreferences extends Mock implements AppPreferences {}

class _MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late _MockFavoritesRemoteDataSource remoteDataSource;
  late _MockSecureStorage secureStorage;
  late _MockAppPreferences appPreferences;
  late _MockNetworkInfo networkInfo;
  late FavoritesRemoteSync sync;

  setUpAll(() {
    registerFallbackValue(MediaType.movie);
  });

  setUp(() {
    remoteDataSource = _MockFavoritesRemoteDataSource();
    secureStorage = _MockSecureStorage();
    appPreferences = _MockAppPreferences();
    networkInfo = _MockNetworkInfo();

    when(() => networkInfo.isConnected).thenAnswer((_) async => true);
    when(() => appPreferences.cleanupPending).thenReturn(false);
    when(() => appPreferences.favoritesOwner).thenReturn('account_123');
    when(
      () => secureStorage.readSessionId(),
    ).thenAnswer((_) async => 'sess-abc');
    when(
      () => remoteDataSource.markFavorite(
        accountId: any(named: 'accountId'),
        sessionId: any(named: 'sessionId'),
        mediaType: any(named: 'mediaType'),
        mediaId: any(named: 'mediaId'),
        favorite: any(named: 'favorite'),
      ),
    ).thenAnswer((_) async {});

    sync = FavoritesRemoteSync(
      remoteDataSource,
      secureStorage,
      appPreferences,
      networkInfo,
    );
  });

  test('is a no-op for guest mode without calling TMDB', () async {
    when(() => appPreferences.favoritesOwner).thenReturn('guest');

    await sync.syncFavorite(
      mediaType: MediaType.movie,
      mediaId: 550,
      favorite: true,
    );

    verifyNever(
      () => remoteDataSource.markFavorite(
        accountId: any(named: 'accountId'),
        sessionId: any(named: 'sessionId'),
        mediaType: any(named: 'mediaType'),
        mediaId: any(named: 'mediaId'),
        favorite: any(named: 'favorite'),
      ),
    );
  });

  test('calls TMDB markFavorite when signed in and online', () async {
    await sync.syncFavorite(
      mediaType: MediaType.movie,
      mediaId: 550,
      favorite: true,
    );

    verify(
      () => remoteDataSource.markFavorite(
        accountId: 123,
        sessionId: 'sess-abc',
        mediaType: MediaType.movie,
        mediaId: 550,
        favorite: true,
      ),
    ).called(1);
  });

  test('throws NetworkFailure when signed in and offline', () async {
    when(() => networkInfo.isConnected).thenAnswer((_) async => false);

    expect(
      () => sync.syncFavorite(
        mediaType: MediaType.tv,
        mediaId: 1396,
        favorite: false,
      ),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('maps DioException attached Failure when markFavorite fails', () async {
    final requestOptions = RequestOptions(path: '/account/123/favorite');
    when(
      () => remoteDataSource.markFavorite(
        accountId: any(named: 'accountId'),
        sessionId: any(named: 'sessionId'),
        mediaType: any(named: 'mediaType'),
        mediaId: any(named: 'mediaId'),
        favorite: any(named: 'favorite'),
      ),
    ).thenThrow(
      DioException(
        requestOptions: requestOptions,
        error: const ServerFailure('TMDB unavailable'),
      ),
    );

    expect(
      () => sync.syncFavorite(
        mediaType: MediaType.movie,
        mediaId: 550,
        favorite: true,
      ),
      throwsA(
        isA<ServerFailure>().having(
          (f) => f.message,
          'message',
          'TMDB unavailable',
        ),
      ),
    );
  });
}
