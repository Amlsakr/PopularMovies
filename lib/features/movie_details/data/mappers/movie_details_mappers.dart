import 'package:popular_movies/core/data/mappers/media_model_mapper_helpers.dart';
import 'package:popular_movies/core/network/tmdb_image_url.dart';
import 'package:popular_movies/core/utils/formatters/sanitizers.dart';
import 'package:popular_movies/core/utils/formatters/string_helpers.dart';

import '../../domain/entities/movie_details.dart';
import '../models/movie_details_model.dart';

extension BelongsToCollectionModelMapper on BelongsToCollectionModel {
  MovieCollection toEntity() => MovieCollection(
    id: id,
    name: name.trim(),
    posterUrl: resolveTmdbImageUrl(posterPath),
    backdropUrl: resolveTmdbImageUrl(backdropPath),
  );
}

extension MovieDetailsModelMapper on MovieDetailsModel {
  MovieDetails toEntity() => MovieDetails(
    id: id ?? 0,
    title: nonEmptyOrNull(title) ?? nonEmptyOrNull(originalTitle) ?? '',
    originalTitle: nonEmptyOrNull(originalTitle) ?? '',
    overview: overview?.trim() ?? '',
    tagline: nonEmptyOrNull(tagline) ?? '',
    status: nonEmptyOrNull(status) ?? '',
    releaseDate: nonEmptyOrNull(releaseDate),
    runtime: sanitizePositiveInt(runtime),
    voteAverage: sanitizeRating(voteAverage),
    voteCount: sanitizeNonNegativeInt(voteCount),
    popularity: popularity ?? 0.0,
    budget: budget,
    revenue: revenue,
    posterUrl: resolveTmdbImageUrl(posterPath),
    backdropUrl: resolveTmdbImageUrl(backdropPath),
    homepage: nonEmptyOrNull(homepage),
    imdbId: nonEmptyOrNull(imdbId),
    originalLanguage: nonEmptyOrNull(originalLanguage) ?? '',
    originCountry: cleanStringList(originCountry),
    genres: mapNonEmptyGenres(genres),
    belongsToCollection: belongsToCollection?.toEntity(),
    productionCompanies: mapNonEmptyProductionCompanies(productionCompanies),
    productionCountries: mapNonEmptyProductionCountries(productionCountries),
    spokenLanguages: mapNonEmptySpokenLanguages(spokenLanguages),
    adult: adult,
    video: video,
  );
}
