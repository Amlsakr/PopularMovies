import 'dart:async';

import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/network/tmdb_image_url.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/storage/json_timestamp_cache.dart';
import 'package:popular_movies/core/storage/user_scoped_data_cleaner.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/favorite_media_model.dart';

abstract interface class FavoritesLocalDataSource
    implements UserScopedDataCleaner {
  String get language;

  String get activeOwner;

  Stream<void> watchChanges();

  List<FavoriteMediaModel> getFavorites({MediaType? mediaType});

  List<FavoriteMediaModel> getFavoritesForOwner(
    String owner, {
    MediaType? mediaType,
  });

  Set<int> getFavoriteIds(MediaType mediaType);

  FavoriteMediaModel? getFavorite(MediaType mediaType, int id);

  Future<void> saveFavorite(FavoriteMediaModel item);

  Future<void> saveFavorites(List<FavoriteMediaModel> items);

  Future<void> removeFavorite(MediaType mediaType, int id);

  Future<void> syncFavoriteIds(MediaType mediaType, Set<int> targetIds);

  Future<void> migrateLegacyFavoritesIfNeeded();

  ({int? runtimeMinutes, int? seasonsCount})? getCachedDetailsMetadata({
    required MediaType mediaType,
    required int id,
  });

  Future<void> clearAll();

  @override
  Future<void> clearOwner(String owner);

  void dispose();
}

@LazySingleton(as: FavoritesLocalDataSource)
class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  FavoritesLocalDataSourceImpl(this._box, this._prefs) {
    _boxSubscription = _box.watch().listen((_) => _emitChange());
  }

  final Box<FavoriteMediaModel> _box;
  final SharedPreferences _prefs;
  final StreamController<void> _changesController =
      StreamController<void>.broadcast();
  StreamSubscription<BoxEvent>? _boxSubscription;
  bool _changeScheduled = false;

  @override
  @disposeMethod
  void dispose() {
    _boxSubscription?.cancel();
    _changesController.close();
  }

  bool get _isCleanupPending =>
      _prefs.getBool(AppConstants.prefsKeyCleanupPending) == true;

  @override
  String get language => AppPreferences.readAppLanguage(_prefs);

  @override
  String get activeOwner => AppPreferences.readFavoritesOwner(_prefs);

  @override
  Stream<void> watchChanges() => _changesController.stream;

  void _emitChange() {
    if (_changesController.isClosed || _changeScheduled) return;
    _changeScheduled = true;
    scheduleMicrotask(() {
      _changeScheduled = false;
      if (!_changesController.isClosed) {
        _changesController.add(null);
      }
    });
  }

  @override
  List<FavoriteMediaModel> getFavorites({MediaType? mediaType}) =>
      getFavoritesForOwner(activeOwner, mediaType: mediaType);

  @override
  List<FavoriteMediaModel> getFavoritesForOwner(
    String owner, {
    MediaType? mediaType,
  }) {
    if (_isCleanupPending) return const [];
    try {
      final items = <FavoriteMediaModel>[];
      for (final value in _box.values) {
        if (value.owner != owner) continue;
        if (mediaType == null || value.parsedMediaType == mediaType) {
          items.add(value);
        }
      }
      items.sort((a, b) {
        final byTime = b.savedAtMillis.compareTo(a.savedAtMillis);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });
      return List<FavoriteMediaModel>.unmodifiable(items);
    } catch (_) {
      return const [];
    }
  }

  @override
  Set<int> getFavoriteIds(MediaType mediaType) {
    if (_isCleanupPending) return const {};
    final owner = activeOwner;
    try {
      final ids = <int>{};
      for (final value in _box.values) {
        if (value.owner == owner &&
            value.parsedMediaType == mediaType &&
            value.id > 0) {
          ids.add(value.id);
        }
      }
      final scopedLegacyIds = _readLegacyIds(mediaType, owner: owner);
      ids.addAll(scopedLegacyIds);
      return Set<int>.unmodifiable(ids);
    } catch (_) {
      return _readLegacyIds(mediaType, owner: owner);
    }
  }

  @override
  FavoriteMediaModel? getFavorite(MediaType mediaType, int id) {
    if (_isCleanupPending || id <= 0) return null;
    try {
      return _box.get(
        FavoriteMediaModel.scopedStorageKey(activeOwner, mediaType, id),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveFavorite(FavoriteMediaModel item) async {
    if (item.id <= 0) return;
    final owner = activeOwner;
    final mediaType = item.parsedMediaType;
    final key = FavoriteMediaModel.scopedStorageKey(owner, mediaType, item.id);
    final existing = _box.get(key);
    final modelToSave = FavoriteMediaModel(
      id: item.id,
      mediaType: item.mediaType,
      title: item.title,
      overview: item.overview,
      posterUrl: item.posterUrl,
      backdropUrl: item.backdropUrl,
      releaseDate: item.releaseDate,
      voteAverage: item.voteAverage,
      voteCount: item.voteCount,
      genreIds: item.genreIds,
      resolvedGenreIds: item.resolvedGenreIds,
      resolvedGenreNames: item.resolvedGenreNames,
      originalLanguage: item.originalLanguage,
      runtimeMinutes: item.runtimeMinutes,
      seasonsCount: item.seasonsCount,
      savedAtMillis: existing != null && item.savedAtMillis == 0
          ? existing.savedAtMillis
          : item.savedAtMillis,
      languageCode: item.languageCode,
      owner: owner,
    );

    await _box.put(key, modelToSave);
    await _persistLegacyIds(mediaType, owner: owner);
    _emitChange();
  }

  @override
  Future<void> saveFavorites(List<FavoriteMediaModel> items) async {
    if (items.isEmpty) return;
    final owner = activeOwner;
    final toPut = <String, FavoriteMediaModel>{};
    final affectedTypes = <MediaType>{};

    for (final item in items) {
      if (item.id <= 0) continue;
      final mediaType = item.parsedMediaType;
      final key = FavoriteMediaModel.scopedStorageKey(
        owner,
        mediaType,
        item.id,
      );
      final existing = _box.get(key);
      toPut[key] = FavoriteMediaModel(
        id: item.id,
        mediaType: item.mediaType,
        title: item.title,
        overview: item.overview,
        posterUrl: item.posterUrl,
        backdropUrl: item.backdropUrl,
        releaseDate: item.releaseDate,
        voteAverage: item.voteAverage,
        voteCount: item.voteCount,
        genreIds: item.genreIds,
        resolvedGenreIds: item.resolvedGenreIds,
        resolvedGenreNames: item.resolvedGenreNames,
        originalLanguage: item.originalLanguage,
        runtimeMinutes: item.runtimeMinutes,
        seasonsCount: item.seasonsCount,
        savedAtMillis: existing != null && item.savedAtMillis == 0
            ? existing.savedAtMillis
            : item.savedAtMillis,
        languageCode: item.languageCode,
        owner: owner,
      );
      affectedTypes.add(mediaType);
    }

    if (toPut.isEmpty) return;
    await _box.putAll(toPut);
    for (final mediaType in affectedTypes) {
      await _persistLegacyIds(mediaType, owner: owner);
    }
    _emitChange();
  }

  @override
  Future<void> removeFavorite(MediaType mediaType, int id) async {
    if (id <= 0) return;
    final owner = activeOwner;
    final key = FavoriteMediaModel.scopedStorageKey(owner, mediaType, id);
    await _box.delete(key);
    await _persistLegacyIds(mediaType, owner: owner);
    _emitChange();
  }

  @override
  Future<void> syncFavoriteIds(MediaType mediaType, Set<int> targetIds) async {
    final owner = activeOwner;
    final keysToDelete = <String>[];
    final existingIds = <int>{};

    for (final entry in _box.toMap().entries) {
      final model = entry.value;
      if (model.owner != owner || model.parsedMediaType != mediaType) continue;
      if (!targetIds.contains(model.id)) {
        keysToDelete.add(entry.key.toString());
      } else {
        existingIds.add(model.id);
      }
    }

    if (keysToDelete.isNotEmpty) {
      await _box.deleteAll(keysToDelete);
    }

    final nowMillis = DateTime.now().millisecondsSinceEpoch;
    final toPut = <String, FavoriteMediaModel>{};
    for (final id in targetIds) {
      if (id <= 0 || existingIds.contains(id)) continue;
      toPut[FavoriteMediaModel.scopedStorageKey(owner, mediaType, id)] =
          _buildFromCacheOrStub(
            owner,
            mediaType,
            id,
            savedAtMillis: nowMillis,
          );
    }

    if (toPut.isNotEmpty) {
      await _box.putAll(toPut);
    }

    await _writeLegacyIds(mediaType, targetIds, owner: owner);
    _emitChange();
  }

  @override
  Future<void> migrateLegacyFavoritesIfNeeded() async {
    if (_isCleanupPending) return;
    final owner = activeOwner;
    final nowMillis = DateTime.now().millisecondsSinceEpoch;
    final toPut = <String, FavoriteMediaModel>{};
    final unscopedKeysToRemove = <String>[];

    for (final mediaType in MediaType.values) {
      final baseKey = switch (mediaType) {
        MediaType.movie => AppConstants.prefsKeyFavoriteMovieIds,
        MediaType.tv => AppConstants.prefsKeyFavoriteTvShowIds,
      };
      final rawUnscoped = _prefs.getStringList(baseKey);
      if (rawUnscoped != null && rawUnscoped.isNotEmpty) {
        for (final raw in rawUnscoped) {
          final id = int.tryParse(raw);
          if (id == null || id <= 0) continue;
          final key = FavoriteMediaModel.scopedStorageKey(owner, mediaType, id);
          if (_box.containsKey(key)) continue;
          toPut[key] = _buildFromCacheOrStub(
            owner,
            mediaType,
            id,
            savedAtMillis: nowMillis,
          );
        }
        unscopedKeysToRemove.add(baseKey);
      }

      final scopedIds = _readLegacyIds(mediaType, owner: owner);
      for (final id in scopedIds) {
        if (id <= 0) continue;
        final key = FavoriteMediaModel.scopedStorageKey(owner, mediaType, id);
        if (_box.containsKey(key)) continue;
        toPut[key] = _buildFromCacheOrStub(
          owner,
          mediaType,
          id,
          savedAtMillis: nowMillis,
        );
      }
    }

    if (toPut.isNotEmpty) {
      await _box.putAll(toPut);
    }
    for (final key in unscopedKeysToRemove) {
      await _prefs.remove(key);
    }
    if (toPut.isNotEmpty) {
      _emitChange();
    }
  }

  @override
  ({int? runtimeMinutes, int? seasonsCount})? getCachedDetailsMetadata({
    required MediaType mediaType,
    required int id,
  }) {
    if (id <= 0) return null;
    try {
      final keyPrefix = _detailsKeyPrefix(mediaType);
      final decoded = JsonTimestampCache.readRawJson(
        _prefs,
        keyPrefix: keyPrefix,
        id: id,
      );
      if (decoded == null) return null;

      if (mediaType == MediaType.movie) {
        final runtime = (decoded['runtime'] as num?)?.toInt();
        if (runtime != null && runtime > 0) {
          return (runtimeMinutes: runtime, seasonsCount: null);
        }
        return null;
      }

      int? episodeRuntime;
      final runtimes = decoded['episode_run_time'];
      if (runtimes is List<dynamic>) {
        for (final entry in runtimes) {
          final parsed = (entry as num?)?.toInt();
          if (parsed != null && parsed > 0) {
            episodeRuntime = parsed;
            break;
          }
        }
      }
      if (episodeRuntime == null) {
        final lastEp = decoded['last_episode_to_air'];
        if (lastEp is Map<String, dynamic>) {
          final lastRuntime = (lastEp['runtime'] as num?)?.toInt();
          if (lastRuntime != null && lastRuntime > 0) {
            episodeRuntime = lastRuntime;
          }
        }
      }
      final seasons = (decoded['number_of_seasons'] as num?)?.toInt();
      final validSeasons = seasons != null && seasons > 0 ? seasons : null;
      if (episodeRuntime == null && validSeasons == null) return null;
      return (runtimeMinutes: episodeRuntime, seasonsCount: validSeasons);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearAll() => clearOwner(activeOwner);

  @override
  Future<void> clearOwner(String owner) async {
    final keysToDelete = <String>[
      for (final entry in _box.toMap().entries)
        if (entry.value.owner == owner) entry.key.toString(),
    ];
    if (keysToDelete.isNotEmpty) {
      await _box.deleteAll(keysToDelete);
    }
    await Future.wait([
      _prefs.remove(
        AppPreferences.scopedFavoritesKey(
          AppConstants.prefsKeyFavoriteMovieIds,
          owner,
        ),
      ),
      _prefs.remove(
        AppPreferences.scopedFavoritesKey(
          AppConstants.prefsKeyFavoriteTvShowIds,
          owner,
        ),
      ),
    ]);
    _emitChange();
  }

  FavoriteMediaModel _buildFromCacheOrStub(
    String owner,
    MediaType mediaType,
    int id, {
    required int savedAtMillis,
  }) {
    final currentLang = language;
    try {
      final decoded = JsonTimestampCache.readRawJson(
        _prefs,
        keyPrefix: _detailsKeyPrefix(mediaType),
        id: id,
      );
      if (decoded != null) {
        final rawGenres = decoded['genres'];
        final genreIds = <int>[];
        final genreNames = <String>[];
        if (rawGenres is List<dynamic>) {
          for (final entry in rawGenres) {
            if (entry is Map<String, dynamic>) {
              final gid = (entry['id'] as num?)?.toInt();
              final gname = (entry['name'] as String?)?.trim() ?? '';
              if (gid != null && gid > 0 && gname.isNotEmpty) {
                genreIds.add(gid);
                genreNames.add(gname);
              }
            }
          }
        }
        final cachedMeta = getCachedDetailsMetadata(
          mediaType: mediaType,
          id: id,
        );
        final titleKey = mediaType == MediaType.movie ? 'title' : 'name';
        final dateKey = mediaType == MediaType.movie
            ? 'release_date'
            : 'first_air_date';
        final title = (decoded[titleKey] as String?)?.trim() ?? '';
        if (title.isNotEmpty) {
          return FavoriteMediaModel(
            id: id,
            mediaType: mediaType.name,
            title: title,
            overview: (decoded['overview'] as String?) ?? '',
            posterUrl: resolveTmdbImageUrl(decoded['poster_path'] as String?),
            backdropUrl: resolveTmdbImageUrl(
              decoded['backdrop_path'] as String?,
            ),
            releaseDate: decoded[dateKey] as String?,
            voteAverage: (decoded['vote_average'] as num?)?.toDouble() ?? 0.0,
            voteCount: (decoded['vote_count'] as num?)?.toInt() ?? 0,
            genreIds: List<int>.unmodifiable(genreIds),
            resolvedGenreIds: List<int>.unmodifiable(genreIds),
            resolvedGenreNames: List<String>.unmodifiable(genreNames),
            originalLanguage: decoded['original_language'] as String?,
            runtimeMinutes: cachedMeta?.runtimeMinutes,
            seasonsCount: cachedMeta?.seasonsCount,
            savedAtMillis: savedAtMillis,
            languageCode: currentLang,
            owner: owner,
          );
        }
      }
    } catch (_) {
      // Fall back to a stub entry for lazy remote hydration.
    }

    return FavoriteMediaModel(
      id: id,
      mediaType: mediaType.name,
      title: '',
      savedAtMillis: savedAtMillis,
      languageCode: '',
      owner: owner,
    );
  }

  String _detailsKeyPrefix(MediaType mediaType) => switch (mediaType) {
    MediaType.movie => '${AppConstants.prefsKeyMovieDetailsPrefix}${language}_',
    MediaType.tv => '${AppConstants.prefsKeyTvShowDetailsPrefix}${language}_',
  };

  Set<int> _readLegacyIds(MediaType mediaType, {required String owner}) =>
      switch (mediaType) {
        MediaType.movie => AppPreferences.readFavoriteMovieIds(
          _prefs,
          owner: owner,
        ),
        MediaType.tv => AppPreferences.readFavoriteTvShowIds(
          _prefs,
          owner: owner,
        ),
      };

  Future<void> _persistLegacyIds(
    MediaType mediaType, {
    required String owner,
  }) async {
    final ids = <int>{};
    for (final value in _box.values) {
      if (value.owner == owner &&
          value.parsedMediaType == mediaType &&
          value.id > 0) {
        ids.add(value.id);
      }
    }
    await _writeLegacyIds(mediaType, ids, owner: owner);
  }

  Future<void> _writeLegacyIds(
    MediaType mediaType,
    Set<int> ids, {
    required String owner,
  }) => switch (mediaType) {
    MediaType.movie => AppPreferences.writeFavoriteMovieIds(
      _prefs,
      ids,
      owner: owner,
    ),
    MediaType.tv => AppPreferences.writeFavoriteTvShowIds(
      _prefs,
      ids,
      owner: owner,
    ),
  };
}
