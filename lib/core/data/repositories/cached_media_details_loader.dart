import 'package:popular_movies/core/data/cache/lru_ttl_cache.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/network/network_info.dart';
import 'package:popular_movies/core/network/repository_guard.dart';

/// Shared cache-first loader for media details repositories.
///
/// Handles:
/// 1. In-memory LRU+TTL cache lookup by `(id, language)`
/// 2. Local persistent cache lookup with freshness check
/// 3. Offline stale-cache fallback when disconnected
/// 4. Remote fetch with language-change race guard and write-through caching
class CachedMediaDetailsLoader<TModel, TEntity> {
  CachedMediaDetailsLoader({
    required NetworkInfo networkInfo,
    required DateTime Function() clock,
    required int maxMemoryEntries,
    required Duration ttl,
  }) : _networkInfo = networkInfo,
       _clock = clock,
       _memoryCache = LruTtlCache<(int, String), TEntity>(
         maxEntries: maxMemoryEntries,
         ttl: ttl,
       );

  final NetworkInfo _networkInfo;
  final DateTime Function() _clock;
  final LruTtlCache<(int, String), TEntity> _memoryCache;

  int get memoryCacheSize => _memoryCache.length;

  Future<Result<TEntity>> load({
    required int id,
    required bool forceRefresh,
    required String Function() getLanguage,
    required TModel? Function(int id) readLocal,
    required DateTime? Function(int id) readLocalTimestamp,
    required Future<void> Function(
      int id,
      TModel model, {
      required DateTime cachedAt,
    })
    writeLocal,
    required Future<TModel> Function(int id) fetchRemote,
    required TEntity Function(TModel model) toEntity,
  }) async {
    final now = _clock();
    final key = (id, getLanguage());
    TEntity? staleFallback;

    if (!forceRefresh) {
      final memoryEntry = _memoryCache.getEntry(key);
      if (memoryEntry != null) {
        if (_memoryCache.isFresh(memoryEntry.cachedAt, now)) {
          _memoryCache.put(key, memoryEntry.value, memoryEntry.cachedAt);
          return Result.success(memoryEntry.value);
        }
        staleFallback = memoryEntry.value;
      }

      final localModel = readLocal(id);
      if (localModel != null) {
        final localTimestamp = readLocalTimestamp(id);
        final entity = toEntity(localModel);
        if (_memoryCache.isFresh(localTimestamp, now)) {
          _memoryCache.put(key, entity, localTimestamp!);
          return Result.success(entity);
        }
        staleFallback = entity;
      }

      if (staleFallback != null && !await _networkInfo.isConnected) {
        return Result.success(staleFallback);
      }
    }

    return guardRemoteCall(
      networkInfo: _networkInfo,
      action: () async {
        final requestLanguage = getLanguage();
        final remoteModel = await fetchRemote(id);
        if (requestLanguage != getLanguage() || requestLanguage != key.$2) {
          return toEntity(remoteModel);
        }
        final fetchedAt = _clock();
        await writeLocal(id, remoteModel, cachedAt: fetchedAt);
        final entity = toEntity(remoteModel);
        _memoryCache.put(key, entity, fetchedAt);
        return entity;
      },
    );
  }
}
