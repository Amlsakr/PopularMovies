import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/datasource/genre_local_data_source.dart';
import 'package:popular_movies/core/data/datasource/genre_remote_data_source.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/repositories/genre_repository.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/repository_guard.dart';

@LazySingleton(as: GenreRepository)
class GenreRepositoryImpl implements GenreRepository {
  GenreRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._networkInfo,
  );

  final GenreRemoteDataSource _remoteDataSource;
  final GenreLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  final Map<MediaType, List<Genre>> _cachedGenresByType = {};
  final Map<MediaType, Map<int, Genre>> _cachedGenreMapsByType = {};

  @override
  Future<Result<List<Genre>>> getGenres(
    MediaType mediaType, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final memoryGenres = _cachedGenresByType[mediaType];
      if (memoryGenres != null && memoryGenres.isNotEmpty) {
        return Result.success(memoryGenres);
      }

      final localModels = _localDataSource.getCachedGenres(mediaType);
      if (localModels.isNotEmpty) {
        final entities = localModels
            .map((model) => model.toEntity())
            .toList(growable: false);
        _updateGenreCache(mediaType, entities);
        return Result.success(entities);
      }
    }

    return guardRemoteCall(
      networkInfo: _networkInfo,
      action: () async {
        final remoteModels = await _remoteDataSource.getGenres(mediaType);
        await _localDataSource.cacheGenres(mediaType, remoteModels);
        final entities = remoteModels
            .map((model) => model.toEntity())
            .toList(growable: false);
        _updateGenreCache(mediaType, entities);
        return entities;
      },
    );
  }

  @override
  Future<Map<int, Genre>> resolveGenreMapBestEffort(MediaType mediaType) async {
    final cached = _cachedGenreMapsByType[mediaType];
    if (cached != null && cached.isNotEmpty) return cached;

    final result = await getGenres(mediaType);
    return result.when(
      success: (_) => _cachedGenreMapsByType[mediaType] ?? const {},
      error: (_) => const {},
    );
  }

  void _updateGenreCache(MediaType mediaType, List<Genre> genres) {
    final immutableGenres = List<Genre>.unmodifiable(genres);
    _cachedGenresByType[mediaType] = immutableGenres;
    _cachedGenreMapsByType[mediaType] = Map<int, Genre>.unmodifiable({
      for (final genre in immutableGenres) genre.id: genre,
    });
  }
}
