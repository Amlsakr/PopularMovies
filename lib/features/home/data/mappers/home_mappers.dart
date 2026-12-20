import 'package:popular_movies/core/network/api_constants.dart';

import '../../domain/entities/genre.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/paginated_result.dart';
import '../../domain/entities/tv_show.dart';
import '../models/genre_model.dart';
import '../models/movie_model.dart';
import '../models/paginated_response_model.dart';
import '../models/tv_show_model.dart';

String? _resolveImageUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  return '${ApiConstants.imageBaseUrl}$path';
}

extension GenreModelMapper on GenreModel {
  Genre toEntity() => Genre(id: id, name: name);
}

extension MovieModelMapper on MovieModel {
  Movie toEntity({Map<int, Genre> genreMap = const {}}) {
    final resolvedGenres = genreIds
        .map((id) => genreMap[id])
        .whereType<Genre>()
        .toList(growable: false);

    return Movie(
      id: id ?? 0,
      title: title ?? originalTitle ?? '',
      originalTitle: originalTitle,
      overview: overview ?? '',
      posterUrl: _resolveImageUrl(posterPath),
      backdropUrl: _resolveImageUrl(backdropPath),
      genreIds: List<int>.unmodifiable(genreIds),
      genres: resolvedGenres,
      releaseDate: releaseDate,
      voteAverage: voteAverage ?? 0.0,
      voteCount: voteCount ?? 0,
      popularity: popularity ?? 0.0,
      adult: adult,
      video: video,
      originalLanguage: originalLanguage,
    );
  }
}

extension TvShowModelMapper on TvShowModel {
  TvShow toEntity() => TvShow(
    id: id ?? 0,
    name: name ?? originalName ?? '',
    originalName: originalName,
    overview: overview ?? '',
    posterUrl: _resolveImageUrl(posterPath),
    backdropUrl: _resolveImageUrl(backdropPath),
    genreIds: List<int>.unmodifiable(genreIds),
    firstAirDate: firstAirDate,
    voteAverage: voteAverage ?? 0.0,
    voteCount: voteCount ?? 0,
    popularity: popularity ?? 0.0,
    adult: adult,
    originalLanguage: originalLanguage,
    originCountry: List<String>.unmodifiable(originCountry),
    mediaType: mediaType,
  );
}

extension PaginatedResponseModelMapper<T> on PaginatedResponseModel<T> {
  PaginatedResult<R> toEntity<R>(R Function(T item) mapper) => PaginatedResult<R>(
    items: results.map(mapper).toList(growable: false),
    page: page,
    totalPages: totalPages,
    totalResults: totalResults,
  );
}
