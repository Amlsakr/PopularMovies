import 'package:popular_movies/core/data/mappers/genre_mapper_helpers.dart';
import 'package:popular_movies/core/data/mappers/media_model_mapper_helpers.dart';
import 'package:popular_movies/core/data/models/movie_model.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/network/tmdb_image_url.dart';

import '../../domain/entities/movie.dart';

export 'package:popular_movies/core/data/mappers/tv_show_mapper.dart';

extension MovieModelMapper on MovieModel {
  Movie toEntity({Map<int, Genre> genreMap = const {}}) {
    return Movie(
      id: id ?? 0,
      title: resolvePreferredTitle(title, originalTitle),
      originalTitle: trimOrNull(originalTitle),
      overview: resolveOverview(overview),
      posterUrl: resolveTmdbImageUrl(posterPath),
      backdropUrl: resolveTmdbImageUrl(backdropPath),
      genreIds: immutableIds(genreIds),
      genres: resolveGenres(genreIds, genreMap),
      releaseDate: releaseDate,
      voteAverage: resolveVoteAverage(voteAverage),
      voteCount: resolveVoteCount(voteCount),
      popularity: resolvePopularity(popularity),
      adult: adult,
      video: video,
      originalLanguage: originalLanguage,
    );
  }
}
