import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/data/models/genre_model.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class GenreLocalDataSource {
  List<GenreModel> getCachedGenres(MediaType mediaType);

  Future<void> cacheGenres(MediaType mediaType, List<GenreModel> genres);

  Future<void> clearCachedGenres(MediaType mediaType);
}

@LazySingleton(as: GenreLocalDataSource)
class GenreLocalDataSourceImpl implements GenreLocalDataSource {
  const GenreLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  String _genreKey(MediaType mediaType) {
    final language = AppPreferences(_prefs).getAppLanguage();
    return switch (mediaType) {
      MediaType.movie => '${AppConstants.prefsKeyMovieGenres}_$language',
      MediaType.tv => '${AppConstants.prefsKeyTvGenres}_$language',
    };
  }

  @override
  List<GenreModel> getCachedGenres(MediaType mediaType) {
    try {
      final raw = _prefs.getString(_genreKey(mediaType));
      if (raw == null || raw.isEmpty) return const [];

      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => GenreModel.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> cacheGenres(MediaType mediaType, List<GenreModel> genres) async {
    final encoded = jsonEncode(genres.map((g) => g.toJson()).toList());
    await _prefs.setString(_genreKey(mediaType), encoded);
  }

  @override
  Future<void> clearCachedGenres(MediaType mediaType) async {
    await _prefs.remove(_genreKey(mediaType));
  }
}
