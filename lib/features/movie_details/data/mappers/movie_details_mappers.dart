import 'package:popular_movies/core/network/tmdb_image_url.dart';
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
    runtime: (runtime != null && runtime! > 0) ? runtime : null,
    voteAverage:
        (voteAverage != null && voteAverage!.isFinite && voteAverage! >= 0)
        ? voteAverage!
        : 0.0,
    voteCount: (voteCount != null && voteCount! >= 0) ? voteCount! : 0,
    popularity: popularity ?? 0.0,
    budget: budget,
    revenue: revenue,
    posterUrl: resolveTmdbImageUrl(posterPath),
    backdropUrl: resolveTmdbImageUrl(backdropPath),
    homepage: nonEmptyOrNull(homepage),
    imdbId: nonEmptyOrNull(imdbId),
    originalLanguage: nonEmptyOrNull(originalLanguage) ?? '',
    originCountry: List<String>.unmodifiable(
      originCountry.map((c) => c.trim()).where((c) => c.isNotEmpty),
    ),
    genres: List<Genre>.unmodifiable(
      genres.map((g) => g.toEntity()).where((g) => g.name.isNotEmpty),
    ),
    belongsToCollection: belongsToCollection?.toEntity(),
    productionCompanies: List<ProductionCompany>.unmodifiable(
      productionCompanies
          .map((c) => c.toEntity())
          .where((c) => c.name.isNotEmpty),
    ),
    productionCountries: List<ProductionCountry>.unmodifiable(
      productionCountries
          .map((c) => c.toEntity())
          .where((c) => c.name.isNotEmpty),
    ),
    spokenLanguages: List<SpokenLanguage>.unmodifiable(
      spokenLanguages
          .map((l) => l.toEntity())
          .where((l) => l.englishName.isNotEmpty || l.name.isNotEmpty),
    ),
    adult: adult,
    video: video,
  );
}
