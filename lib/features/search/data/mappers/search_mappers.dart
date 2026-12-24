import 'package:popular_movies/core/data/mappers/genre_mapper_helpers.dart';
import 'package:popular_movies/core/data/models/movie_model.dart';
import 'package:popular_movies/core/data/models/tv_show_model.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/network/tmdb_image_url.dart';
import 'package:popular_movies/core/utils/formatters/iso_date_parser.dart';
import 'package:popular_movies/core/utils/formatters/string_helpers.dart';

import '../../domain/entities/search_media_type.dart';
import '../../domain/entities/search_result_item.dart';

extension SearchMovieModelMapper on MovieModel {
  SearchResultItem toSearchEntity({
    Map<int, Genre> genreMap = const {},
    int? cachedRuntimeMinutes,
  }) {
    final resolvedTitle =
        nonEmptyOrNull(title) ?? nonEmptyOrNull(originalTitle) ?? '';

    return SearchResultItem(
      id: id ?? 0,
      mediaType: SearchMediaType.movie,
      title: resolvedTitle,
      originalTitle: originalTitle?.trim(),
      overview: overview?.trim() ?? '',
      posterUrl: resolveTmdbImageUrl(posterPath),
      backdropUrl: resolveTmdbImageUrl(backdropPath),
      genreIds: List<int>.unmodifiable(genreIds),
      genres: resolveGenres(genreIds, genreMap),
      releaseDate: releaseDate,
      releaseYear: extractIsoYear(releaseDate),
      voteAverage: voteAverage ?? 0.0,
      voteCount: voteCount ?? 0,
      popularity: popularity ?? 0.0,
      adult: adult,
      originalLanguage: originalLanguage?.trim(),
      runtimeMinutes: cachedRuntimeMinutes,
    );
  }
}

extension SearchTvShowModelMapper on TvShowModel {
  SearchResultItem toSearchEntity({
    Map<int, Genre> genreMap = const {},
    int? cachedRuntimeMinutes,
    int? cachedSeasonsCount,
  }) {
    final resolvedTitle =
        nonEmptyOrNull(name) ?? nonEmptyOrNull(originalName) ?? '';

    return SearchResultItem(
      id: id ?? 0,
      mediaType: SearchMediaType.tv,
      title: resolvedTitle,
      originalTitle: originalName?.trim(),
      overview: overview?.trim() ?? '',
      posterUrl: resolveTmdbImageUrl(posterPath),
      backdropUrl: resolveTmdbImageUrl(backdropPath),
      genreIds: List<int>.unmodifiable(genreIds),
      genres: resolveGenres(genreIds, genreMap),
      releaseDate: firstAirDate,
      releaseYear: extractIsoYear(firstAirDate),
      voteAverage: voteAverage ?? 0.0,
      voteCount: voteCount ?? 0,
      popularity: popularity ?? 0.0,
      adult: adult,
      originalLanguage: originalLanguage?.trim(),
      runtimeMinutes: cachedRuntimeMinutes,
      seasonsCount: cachedSeasonsCount,
    );
  }
}
