import 'package:popular_movies/core/data/mappers/genre_mapper_helpers.dart';
import 'package:popular_movies/core/data/mappers/media_model_mapper_helpers.dart';
import 'package:popular_movies/core/data/models/movie_model.dart';
import 'package:popular_movies/core/data/models/tv_show_model.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/network/tmdb_image_url.dart';

import '../../domain/entities/movie.dart';
import '../../domain/entities/tv_show.dart';

extension MovieModelMapper on MovieModel {
  Movie toEntity({Map<int, Genre> genreMap = const {}}) {
    return Movie(
      id: id ?? 0,
      title: title ?? originalTitle ?? '',
      originalTitle: originalTitle,
      overview: overview ?? '',
      posterUrl: resolveTmdbImageUrl(posterPath),
      backdropUrl: resolveTmdbImageUrl(backdropPath),
      genreIds: immutableIds(genreIds),
      genres: resolveGenres(genreIds, genreMap),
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
    posterUrl: resolveTmdbImageUrl(posterPath),
    backdropUrl: resolveTmdbImageUrl(backdropPath),
    genreIds: immutableIds(genreIds),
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
