import 'package:popular_movies/core/network/tmdb_image_url.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';

import '../../domain/entities/movie_details.dart';
import '../models/movie_details_model.dart';

String? _nonEmptyOrNull(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed;
}

extension BelongsToCollectionModelMapper on BelongsToCollectionModel {
  MovieCollection toEntity() => MovieCollection(
    id: id,
    name: name.trim(),
    posterUrl: resolveTmdbImageUrl(posterPath),
    backdropUrl: resolveTmdbImageUrl(backdropPath),
  );
}

extension ProductionCompanyModelMapper on ProductionCompanyModel {
  ProductionCompany toEntity() => ProductionCompany(
    id: id,
    name: name.trim(),
    logoUrl: resolveTmdbImageUrl(logoPath),
    originCountry: originCountry.trim(),
  );
}

extension ProductionCountryModelMapper on ProductionCountryModel {
  ProductionCountry toEntity() =>
      ProductionCountry(iso31661: iso31661.trim(), name: name.trim());
}

extension SpokenLanguageModelMapper on SpokenLanguageModel {
  SpokenLanguage toEntity() => SpokenLanguage(
    englishName: englishName.trim(),
    iso6391: iso6391.trim(),
    name: name.trim(),
  );
}

extension MovieDetailsModelMapper on MovieDetailsModel {
  MovieDetails toEntity() => MovieDetails(
    id: id ?? 0,
    title:
        _nonEmptyOrNull(title) ??
        _nonEmptyOrNull(originalTitle) ??
        AppString.notAvailable,
    originalTitle: _nonEmptyOrNull(originalTitle) ?? '',
    overview: overview?.trim() ?? '',
    tagline: _nonEmptyOrNull(tagline) ?? '',
    status: _nonEmptyOrNull(status) ?? '',
    releaseDate: _nonEmptyOrNull(releaseDate),
    runtime: (runtime != null && runtime! > 0) ? runtime : null,
    voteAverage: voteAverage ?? 0.0,
    voteCount: voteCount ?? 0,
    popularity: popularity ?? 0.0,
    budget: budget,
    revenue: revenue,
    posterUrl: resolveTmdbImageUrl(posterPath),
    backdropUrl: resolveTmdbImageUrl(backdropPath),
    homepage: _nonEmptyOrNull(homepage),
    imdbId: _nonEmptyOrNull(imdbId),
    originalLanguage: _nonEmptyOrNull(originalLanguage) ?? '',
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
