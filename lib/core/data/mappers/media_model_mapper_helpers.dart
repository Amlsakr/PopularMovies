import 'package:popular_movies/core/data/models/genre_model.dart';
import 'package:popular_movies/core/data/models/media_metadata_model.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_metadata.dart';
import 'package:popular_movies/core/utils/formatters/string_helpers.dart';

String resolvePreferredTitle(String? primary, String? fallback) =>
    nonEmptyOrNull(primary) ?? nonEmptyOrNull(fallback) ?? '';

List<int> immutableIds(Iterable<int> ids) => List<int>.unmodifiable(ids);

String resolveOverview(String? overview) => overview?.trim() ?? '';

String? trimOrNull(String? value) => nonEmptyOrNull(value);

double resolveVoteAverage(double? value) => value ?? 0.0;

int resolveVoteCount(int? value) => value ?? 0;

double resolvePopularity(double? value) => value ?? 0.0;

List<Genre> mapNonEmptyGenres(Iterable<GenreModel> genres) =>
    List<Genre>.unmodifiable(
      genres.map((g) => g.toEntity()).where((g) => g.name.isNotEmpty),
    );

List<ProductionCompany> mapNonEmptyProductionCompanies(
  Iterable<ProductionCompanyModel> companies,
) => List<ProductionCompany>.unmodifiable(
  companies.map((c) => c.toEntity()).where((c) => c.name.isNotEmpty),
);

List<ProductionCountry> mapNonEmptyProductionCountries(
  Iterable<ProductionCountryModel> countries,
) => List<ProductionCountry>.unmodifiable(
  countries.map((c) => c.toEntity()).where((c) => c.name.isNotEmpty),
);

List<SpokenLanguage> mapNonEmptySpokenLanguages(
  Iterable<SpokenLanguageModel> languages,
) => List<SpokenLanguage>.unmodifiable(
  languages
      .map((l) => l.toEntity())
      .where((l) => l.englishName.isNotEmpty || l.name.isNotEmpty),
);

List<String> extractGenreNames(Iterable<Genre> genres) => [
  for (final genre in genres)
    if (genre.name.trim().isNotEmpty) genre.name.trim(),
];
