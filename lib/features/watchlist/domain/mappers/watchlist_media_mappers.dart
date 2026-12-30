import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';
import 'package:popular_movies/features/home/domain/entities/movie.dart';
import 'package:popular_movies/features/movie_details/domain/entities/movie_details.dart';
import 'package:popular_movies/features/search/domain/entities/search_result_item.dart';
import 'package:popular_movies/features/tv_show_details/domain/entities/tv_show_details.dart';

import '../entities/watchlist_media.dart';

extension MovieToWatchlistMediaX on Movie {
  WatchlistMedia toWatchlistMedia() => WatchlistMedia(
    id: id,
    mediaType: MediaType.movie,
    title: title,
    overview: overview,
    posterUrl: posterUrl,
    backdropUrl: backdropUrl,
    releaseDate: releaseDate,
    voteAverage: voteAverage,
    voteCount: voteCount,
    genreIds: genreIds,
    originalLanguage: originalLanguage,
  );
}

extension TvShowToWatchlistMediaX on TvShow {
  WatchlistMedia toWatchlistMedia() => WatchlistMedia(
    id: id,
    mediaType: MediaType.tv,
    title: name,
    overview: overview,
    posterUrl: posterUrl,
    backdropUrl: backdropUrl,
    releaseDate: firstAirDate,
    voteAverage: voteAverage,
    voteCount: voteCount,
    genreIds: genreIds,
    originalLanguage: originalLanguage,
  );
}

extension MovieDetailsToWatchlistMediaX on MovieDetails {
  WatchlistMedia toWatchlistMedia() => WatchlistMedia(
    id: id,
    mediaType: MediaType.movie,
    title: title,
    overview: overview,
    posterUrl: posterUrl,
    backdropUrl: backdropUrl,
    releaseDate: releaseDate,
    voteAverage: voteAverage,
    voteCount: voteCount,
    genres: genres,
    originalLanguage: originalLanguage,
  );
}

extension TvShowDetailsToWatchlistMediaX on TvShowDetails {
  WatchlistMedia toWatchlistMedia() => WatchlistMedia(
    id: id,
    mediaType: MediaType.tv,
    title: name,
    overview: overview,
    posterUrl: posterUrl,
    backdropUrl: backdropUrl,
    releaseDate: firstAirDate,
    voteAverage: voteAverage,
    voteCount: voteCount,
    genres: genres,
    originalLanguage: originalLanguage,
  );
}

extension SearchResultItemToWatchlistMediaX on SearchResultItem {
  WatchlistMedia toWatchlistMedia() => WatchlistMedia(
    id: id,
    mediaType: mediaType,
    title: title,
    overview: overview,
    posterUrl: posterUrl,
    backdropUrl: backdropUrl,
    releaseDate: releaseDate,
    voteAverage: voteAverage,
    voteCount: voteCount,
    genreIds: genreIds,
    originalLanguage: originalLanguage,
  );
}
