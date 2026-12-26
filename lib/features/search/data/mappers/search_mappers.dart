import 'package:popular_movies/core/data/mappers/genre_mapper_helpers.dart';
import 'package:popular_movies/core/data/mappers/media_model_mapper_helpers.dart';
import 'package:popular_movies/core/data/models/movie_model.dart';
import 'package:popular_movies/core/data/models/tv_show_model.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/network/tmdb_image_url.dart';
import 'package:popular_movies/core/utils/formatters/iso_date_parser.dart';

import '../../domain/entities/search_media_type.dart';
import '../../domain/entities/search_result_item.dart';

extension SearchMovieModelMapper on MovieModel {
  SearchResultItem toSearchEntity({
    Map<int, Genre> genreMap = const {},
    int? cachedRuntimeMinutes,
  }) {
    final resolvedTitle = resolvePreferredTitle(title, originalTitle);

    return SearchResultItem(
      id: id ?? 0,
      mediaType: SearchMediaType.movie,
      title: resolvedTitle,
      originalTitle: trimOrNull(originalTitle),
      overview: resolveOverview(overview),
      posterUrl: resolveTmdbImageUrl(posterPath),
      backdropUrl: resolveTmdbImageUrl(backdropPath),
      genreIds: immutableIds(genreIds),
      genres: resolveGenres(genreIds, genreMap),
      releaseDate: releaseDate,
      releaseYear: extractIsoYear(releaseDate),
      voteAverage: resolveVoteAverage(voteAverage),
      voteCount: resolveVoteCount(voteCount),
      popularity: resolvePopularity(popularity),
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
    final resolvedTitle = resolvePreferredTitle(name, originalName);

    return SearchResultItem(
      id: id ?? 0,
      mediaType: SearchMediaType.tv,
      title: resolvedTitle,
      originalTitle: trimOrNull(originalName),
      overview: resolveOverview(overview),
      posterUrl: resolveTmdbImageUrl(posterPath),
      backdropUrl: resolveTmdbImageUrl(backdropPath),
      genreIds: immutableIds(genreIds),
      genres: resolveGenres(genreIds, genreMap),
      releaseDate: firstAirDate,
      releaseYear: extractIsoYear(firstAirDate),
      voteAverage: resolveVoteAverage(voteAverage),
      voteCount: resolveVoteCount(voteCount),
      popularity: resolvePopularity(popularity),
      adult: adult,
      originalLanguage: originalLanguage?.trim(),
      runtimeMinutes: cachedRuntimeMinutes,
      seasonsCount: cachedSeasonsCount,
    );
  }
}
