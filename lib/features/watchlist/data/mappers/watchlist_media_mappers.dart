import 'package:popular_movies/core/data/models/movie_model.dart';
import 'package:popular_movies/core/data/models/tv_show_model.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/network/tmdb_image_url.dart';

import '../../domain/entities/watchlist_media.dart';

extension MovieModelToWatchlistX on MovieModel {
  WatchlistMedia toWatchlistMedia({
    Map<int, Genre> genreMap = const {},
  }) {
    final resolvedGenres = <Genre>[
      for (final gid in genreIds)
        if (genreMap.containsKey(gid)) genreMap[gid]!,
    ];
    return WatchlistMedia(
      id: id ?? 0,
      mediaType: MediaType.movie,
      title: (title ?? '').trim(),
      overview: (overview ?? '').trim(),
      posterUrl: resolveTmdbImageUrl(posterPath),
      backdropUrl: resolveTmdbImageUrl(backdropPath),
      releaseDate: releaseDate,
      voteAverage: voteAverage ?? 0.0,
      voteCount: voteCount ?? 0,
      genreIds: List<int>.unmodifiable(genreIds),
      genres: List<Genre>.unmodifiable(resolvedGenres),
      originalLanguage: originalLanguage,
    );
  }
}

extension TvShowModelToWatchlistX on TvShowModel {
  WatchlistMedia toWatchlistMedia({
    Map<int, Genre> genreMap = const {},
  }) {
    final resolvedGenres = <Genre>[
      for (final gid in genreIds)
        if (genreMap.containsKey(gid)) genreMap[gid]!,
    ];
    return WatchlistMedia(
      id: id ?? 0,
      mediaType: MediaType.tv,
      title: (name ?? '').trim(),
      overview: (overview ?? '').trim(),
      posterUrl: resolveTmdbImageUrl(posterPath),
      backdropUrl: resolveTmdbImageUrl(backdropPath),
      releaseDate: firstAirDate,
      voteAverage: voteAverage ?? 0.0,
      voteCount: voteCount ?? 0,
      genreIds: List<int>.unmodifiable(genreIds),
      genres: List<Genre>.unmodifiable(resolvedGenres),
      originalLanguage: originalLanguage,
    );
  }
}
