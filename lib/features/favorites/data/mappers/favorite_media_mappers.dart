import 'dart:math' as math;

import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';
import 'package:popular_movies/features/home/domain/entities/movie.dart';
import 'package:popular_movies/features/movie_details/domain/entities/movie_details.dart';
import 'package:popular_movies/features/search/domain/entities/search_result_item.dart';
import 'package:popular_movies/features/tv_show_details/domain/entities/tv_show_details.dart';

import '../../domain/entities/favorite_media.dart';
import '../models/favorite_media_model.dart';

extension FavoriteMediaModelMapper on FavoriteMediaModel {
  FavoriteMedia toEntity() {
    final pairCount = math.min(
      resolvedGenreIds.length,
      resolvedGenreNames.length,
    );
    final genres = <Genre>[
      for (var i = 0; i < pairCount; i++)
        Genre(id: resolvedGenreIds[i], name: resolvedGenreNames[i]),
    ];

    return FavoriteMedia(
      id: id,
      mediaType: parsedMediaType,
      title: title,
      overview: overview,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      releaseDate: releaseDate,
      voteAverage: voteAverage,
      voteCount: voteCount,
      genreIds: List<int>.unmodifiable(genreIds),
      genres: List<Genre>.unmodifiable(genres),
      originalLanguage: originalLanguage,
      runtimeMinutes: runtimeMinutes,
      seasonsCount: seasonsCount,
      savedAt: DateTime.fromMillisecondsSinceEpoch(savedAtMillis),
      languageCode: languageCode,
    );
  }
}

extension FavoriteMediaEntityMapper on FavoriteMedia {
  FavoriteMediaModel toModel() {
    final resolvedIds = <int>[];
    final resolvedNames = <String>[];
    for (final genre in genres) {
      resolvedIds.add(genre.id);
      resolvedNames.add(genre.name);
    }

    return FavoriteMediaModel(
      id: id,
      mediaType: mediaType.name,
      title: title,
      overview: overview,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      releaseDate: releaseDate,
      voteAverage: voteAverage,
      voteCount: voteCount,
      genreIds: List<int>.unmodifiable(genreIds),
      resolvedGenreIds: List<int>.unmodifiable(resolvedIds),
      resolvedGenreNames: List<String>.unmodifiable(resolvedNames),
      originalLanguage: originalLanguage,
      runtimeMinutes: runtimeMinutes,
      seasonsCount: seasonsCount,
      savedAtMillis: savedAt.millisecondsSinceEpoch,
      languageCode: languageCode,
    );
  }
}

extension MovieToFavoriteMapper on Movie {
  FavoriteMedia toFavoriteMedia({
    required String languageCode,
    int? cachedRuntimeMinutes,
    DateTime? savedAt,
  }) {
    return FavoriteMedia(
      id: id,
      mediaType: MediaType.movie,
      title: title,
      overview: overview,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      releaseDate: releaseDate,
      voteAverage: voteAverage,
      voteCount: voteCount,
      genreIds: List<int>.unmodifiable(genreIds),
      genres: List<Genre>.unmodifiable(genres),
      originalLanguage: originalLanguage,
      runtimeMinutes: cachedRuntimeMinutes,
      savedAt: savedAt ?? DateTime.now(),
      languageCode: languageCode,
    );
  }
}

extension TvShowToFavoriteMapper on TvShow {
  FavoriteMedia toFavoriteMedia({
    required String languageCode,
    List<Genre> genres = const [],
    int? cachedRuntimeMinutes,
    int? cachedSeasonsCount,
    DateTime? savedAt,
  }) {
    return FavoriteMedia(
      id: id,
      mediaType: MediaType.tv,
      title: name,
      overview: overview,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      releaseDate: firstAirDate,
      voteAverage: voteAverage,
      voteCount: voteCount,
      genreIds: List<int>.unmodifiable(genreIds),
      genres: List<Genre>.unmodifiable(genres),
      originalLanguage: originalLanguage,
      runtimeMinutes: cachedRuntimeMinutes,
      seasonsCount: cachedSeasonsCount,
      savedAt: savedAt ?? DateTime.now(),
      languageCode: languageCode,
    );
  }
}

extension SearchResultItemToFavoriteMapper on SearchResultItem {
  FavoriteMedia toFavoriteMedia({
    required String languageCode,
    DateTime? savedAt,
  }) {
    return FavoriteMedia(
      id: id,
      mediaType: mediaType,
      title: title,
      overview: overview,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      releaseDate: releaseDate,
      voteAverage: voteAverage,
      voteCount: voteCount,
      genreIds: List<int>.unmodifiable(genreIds),
      genres: List<Genre>.unmodifiable(genres),
      originalLanguage: originalLanguage,
      runtimeMinutes: runtimeMinutes,
      seasonsCount: seasonsCount,
      savedAt: savedAt ?? DateTime.now(),
      languageCode: languageCode,
    );
  }
}

extension MovieDetailsToFavoriteMapper on MovieDetails {
  FavoriteMedia toFavoriteMedia({
    required String languageCode,
    DateTime? savedAt,
  }) {
    return FavoriteMedia(
      id: id,
      mediaType: MediaType.movie,
      title: title,
      overview: overview,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      releaseDate: releaseDate,
      voteAverage: voteAverage,
      voteCount: voteCount,
      genreIds: List<int>.unmodifiable(genres.map((g) => g.id)),
      genres: List<Genre>.unmodifiable(genres),
      originalLanguage: originalLanguage.isNotEmpty ? originalLanguage : null,
      runtimeMinutes: runtime != null && runtime! > 0 ? runtime : null,
      savedAt: savedAt ?? DateTime.now(),
      languageCode: languageCode,
    );
  }
}

extension TvShowDetailsToFavoriteMapper on TvShowDetails {
  FavoriteMedia toFavoriteMedia({
    required String languageCode,
    DateTime? savedAt,
  }) {
    final runtime = primaryEpisodeRuntime;
    return FavoriteMedia(
      id: id,
      mediaType: MediaType.tv,
      title: name,
      overview: overview,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      releaseDate: firstAirDate,
      voteAverage: voteAverage,
      voteCount: voteCount,
      genreIds: List<int>.unmodifiable(genres.map((g) => g.id)),
      genres: List<Genre>.unmodifiable(genres),
      originalLanguage: originalLanguage.isNotEmpty ? originalLanguage : null,
      runtimeMinutes: runtime != null && runtime > 0 ? runtime : null,
      seasonsCount: numberOfSeasons > 0 ? numberOfSeasons : null,
      savedAt: savedAt ?? DateTime.now(),
      languageCode: languageCode,
    );
  }
}
