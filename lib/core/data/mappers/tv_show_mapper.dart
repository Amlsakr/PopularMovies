import 'package:popular_movies/core/data/mappers/media_model_mapper_helpers.dart';
import 'package:popular_movies/core/data/models/tv_show_model.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';
import 'package:popular_movies/core/network/tmdb_image_url.dart';

extension TvShowModelMapper on TvShowModel {
  TvShow toEntity() => TvShow(
    id: id ?? 0,
    name: resolvePreferredTitle(name, originalName),
    originalName: trimOrNull(originalName),
    overview: resolveOverview(overview),
    posterUrl: resolveTmdbImageUrl(posterPath),
    backdropUrl: resolveTmdbImageUrl(backdropPath),
    genreIds: immutableIds(genreIds),
    firstAirDate: firstAirDate,
    voteAverage: resolveVoteAverage(voteAverage),
    voteCount: resolveVoteCount(voteCount),
    popularity: resolvePopularity(popularity),
    adult: adult,
    originalLanguage: originalLanguage,
    originCountry: List<String>.unmodifiable(originCountry),
    mediaType: mediaType,
  );
}
