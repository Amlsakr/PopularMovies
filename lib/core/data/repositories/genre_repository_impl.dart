import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/datasource/genre_local_data_source.dart';
import 'package:popular_movies/core/data/datasource/genre_remote_data_source.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/repositories/genre_repository.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/repository_guard.dart';
import 'package:popular_movies/core/storage/app_preference.dart';

@LazySingleton(as: GenreRepository)
class GenreRepositoryImpl implements GenreRepository {
  GenreRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._networkInfo,
    this._appPreferences,
  );

  final GenreRemoteDataSource _remoteDataSource;
  final GenreLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;
  final AppPreferences _appPreferences;

  final Map<(MediaType, String), List<Genre>> _cachedGenresByKey = {};
  final Map<(MediaType, String), Map<int, Genre>> _cachedGenreMapsByKey = {};

  (MediaType, String) _cacheKey(MediaType mediaType) =>
      (mediaType, _appPreferences.getAppLanguage());

  @override
  Future<Result<List<Genre>>> getGenres(
    MediaType mediaType, {
    bool forceRefresh = false,
  }) async {
    final key = _cacheKey(mediaType);
    if (!forceRefresh) {
      final memoryGenres = _cachedGenresByKey[key];
      if (memoryGenres != null && memoryGenres.isNotEmpty) {
        return Result.success(memoryGenres);
      }

      final localModels = _localDataSource.getCachedGenres(mediaType);
      if (localModels.isNotEmpty) {
        final entities = localModels
            .map((model) => model.toEntity())
            .toList(growable: false);
        _updateGenreCache(key, entities);
        return Result.success(entities);
      }
    }

    return guardRemoteCall(
      networkInfo: _networkInfo,
      action: () async {
        final remoteModels = await _remoteDataSource.getGenres(mediaType);
        if (key != _cacheKey(mediaType)) return <Genre>[];
        await _localDataSource.cacheGenres(mediaType, remoteModels);
        final entities = remoteModels
            .map((model) => model.toEntity())
            .toList(growable: false);
        _updateGenreCache(key, entities);
        return entities;
      },
    );
  }

  @override
  Future<Map<int, Genre>> resolveGenreMapBestEffort(MediaType mediaType) async {
    final key = _cacheKey(mediaType);
    final cached = _cachedGenreMapsByKey[key];
    if (cached != null && cached.isNotEmpty) return cached;

    final result = await getGenres(mediaType);
    return result.when(
      success: (_) => _cachedGenreMapsByKey[key] ?? const {},
      error: (_) => const {},
    );
  }

  void _updateGenreCache((MediaType, String) key, List<Genre> genres) {
    final immutableGenres = List<Genre>.unmodifiable(genres);
    _cachedGenresByKey[key] = immutableGenres;
    _cachedGenreMapsByKey[key] = Map<int, Genre>.unmodifiable({
      for (final genre in immutableGenres) genre.id: genre,
    });
  }
}
