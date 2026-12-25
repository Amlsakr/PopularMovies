import 'package:popular_movies/core/network/tmdb_image_url.dart';
import 'package:popular_movies/core/utils/formatters/sanitizers.dart';
import 'package:popular_movies/core/utils/formatters/string_helpers.dart';

import '../../domain/entities/tv_show_details.dart';
import '../models/tv_show_details_model.dart';

extension TvCreatorModelMapper on TvCreatorModel {
  TvCreator toEntity() => TvCreator(
    id: id,
    creditId: creditId.trim(),
    name: nonEmptyOrNull(name) ?? nonEmptyOrNull(originalName) ?? '',
    originalName: originalName.trim(),
    gender: gender,
    profileUrl: resolveTmdbImageUrl(profilePath),
  );
}

extension TvNetworkModelMapper on TvNetworkModel {
  TvNetwork toEntity() => TvNetwork(
    id: id,
    name: name.trim(),
    logoUrl: resolveTmdbImageUrl(logoPath),
    originCountry: originCountry.trim(),
  );
}

extension TvSeasonModelMapper on TvSeasonModel {
  TvSeason toEntity() => TvSeason(
    id: id,
    name: name.trim(),
    overview: overview.trim(),
    airDate: nonEmptyOrNull(airDate),
    episodeCount: sanitizeNonNegativeInt(episodeCount),
    seasonNumber: sanitizeNonNegativeInt(seasonNumber),
    voteAverage: sanitizeRating(voteAverage),
    posterUrl: resolveTmdbImageUrl(posterPath),
  );
}

extension TvEpisodeSummaryModelMapper on TvEpisodeSummaryModel {
  TvEpisodeSummary toEntity() => TvEpisodeSummary(
    id: id,
    name: name.trim(),
    overview: overview.trim(),
    airDate: nonEmptyOrNull(airDate),
    episodeNumber: sanitizeNonNegativeInt(episodeNumber),
    seasonNumber: sanitizeNonNegativeInt(seasonNumber),
    episodeType: episodeType.trim(),
    productionCode: productionCode.trim(),
    runtime: sanitizePositiveInt(runtime),
    showId: showId,
    voteAverage: sanitizeRating(voteAverage),
    voteCount: sanitizeNonNegativeInt(voteCount),
    stillUrl: resolveTmdbImageUrl(stillPath),
  );
}

extension TvShowDetailsModelMapper on TvShowDetailsModel {
  TvShowDetails toEntity() => TvShowDetails(
    id: id ?? 0,
    name: nonEmptyOrNull(name) ?? nonEmptyOrNull(originalName) ?? '',
    originalName: nonEmptyOrNull(originalName) ?? '',
    overview: overview?.trim() ?? '',
    tagline: nonEmptyOrNull(tagline) ?? '',
    status: nonEmptyOrNull(status) ?? '',
    type: nonEmptyOrNull(type) ?? '',
    firstAirDate: nonEmptyOrNull(firstAirDate),
    lastAirDate: nonEmptyOrNull(lastAirDate),
    inProduction: inProduction,
    episodeRunTime: List<int>.unmodifiable(
      episodeRunTime.where((minutes) => minutes > 0),
    ),
    numberOfSeasons: sanitizeNonNegativeInt(numberOfSeasons),
    numberOfEpisodes: sanitizeNonNegativeInt(numberOfEpisodes),
    voteAverage: sanitizeRating(voteAverage),
    voteCount: sanitizeNonNegativeInt(voteCount),
    popularity: popularity ?? 0.0,
    posterUrl: resolveTmdbImageUrl(posterPath),
    backdropUrl: resolveTmdbImageUrl(backdropPath),
    homepage: nonEmptyOrNull(homepage),
    originalLanguage: nonEmptyOrNull(originalLanguage) ?? '',
    languages: cleanStringList(languages),
    originCountry: cleanStringList(originCountry),
    genres: List<Genre>.unmodifiable(
      genres.map((g) => g.toEntity()).where((g) => g.name.isNotEmpty),
    ),
    createdBy: List<TvCreator>.unmodifiable(
      createdBy.map((c) => c.toEntity()).where((c) => c.name.isNotEmpty),
    ),
    networks: List<TvNetwork>.unmodifiable(
      networks.map((n) => n.toEntity()).where((n) => n.name.isNotEmpty),
    ),
    seasons: List<TvSeason>.unmodifiable(seasons.map((s) => s.toEntity())),
    lastEpisodeToAir: lastEpisodeToAir?.toEntity(),
    nextEpisodeToAir: nextEpisodeToAir?.toEntity(),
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
  );
}
