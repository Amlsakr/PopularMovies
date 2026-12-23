import 'package:equatable/equatable.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_metadata.dart';
import 'package:popular_movies/core/utils/formatters/iso_date_parser.dart';

export 'package:popular_movies/core/domain/entities/genre.dart';
export 'package:popular_movies/core/domain/entities/media_metadata.dart';

class TvCreator extends Equatable {
  const TvCreator({
    required this.id,
    required this.name,
    this.creditId = '',
    this.originalName = '',
    this.gender = 0,
    this.profileUrl,
  });

  final int id;
  final String creditId;
  final String name;
  final String originalName;
  final int gender;
  final String? profileUrl;

  @override
  List<Object?> get props => [
    id,
    creditId,
    name,
    originalName,
    gender,
    profileUrl,
  ];
}

class TvNetwork extends Equatable {
  const TvNetwork({
    required this.id,
    required this.name,
    this.logoUrl,
    this.originCountry = '',
  });

  final int id;
  final String name;
  final String? logoUrl;
  final String originCountry;

  @override
  List<Object?> get props => [id, name, logoUrl, originCountry];
}

class TvSeason extends Equatable {
  const TvSeason({
    required this.id,
    required this.name,
    this.overview = '',
    this.airDate,
    this.episodeCount = 0,
    this.seasonNumber = 0,
    this.voteAverage = 0.0,
    this.posterUrl,
  });

  final int id;
  final String name;
  final String overview;
  final String? airDate;
  final int episodeCount;
  final int seasonNumber;
  final double voteAverage;
  final String? posterUrl;

  @override
  List<Object?> get props => [
    id,
    name,
    overview,
    airDate,
    episodeCount,
    seasonNumber,
    voteAverage,
    posterUrl,
  ];
}

class TvEpisodeSummary extends Equatable {
  const TvEpisodeSummary({
    required this.id,
    required this.name,
    this.overview = '',
    this.airDate,
    this.episodeNumber = 0,
    this.seasonNumber = 0,
    this.episodeType = '',
    this.productionCode = '',
    this.runtime,
    this.showId = 0,
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.stillUrl,
  });

  final int id;
  final String name;
  final String overview;
  final String? airDate;
  final int episodeNumber;
  final int seasonNumber;
  final String episodeType;
  final String productionCode;
  final int? runtime;
  final int showId;
  final double voteAverage;
  final int voteCount;
  final String? stillUrl;

  static const String finaleEpisodeType = 'finale';

  bool get isFinale => episodeType.trim().toLowerCase() == finaleEpisodeType;

  @override
  List<Object?> get props => [
    id,
    name,
    overview,
    airDate,
    episodeNumber,
    seasonNumber,
    episodeType,
    productionCode,
    runtime,
    showId,
    voteAverage,
    voteCount,
    stillUrl,
  ];
}

class TvShowDetails extends Equatable {
  const TvShowDetails({
    required this.id,
    required this.name,
    this.originalName = '',
    this.overview = '',
    this.tagline = '',
    this.status = '',
    this.type = '',
    this.firstAirDate,
    this.lastAirDate,
    this.inProduction = false,
    this.episodeRunTime = const [],
    this.numberOfSeasons = 0,
    this.numberOfEpisodes = 0,
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.popularity = 0.0,
    this.posterUrl,
    this.backdropUrl,
    this.homepage,
    this.originalLanguage = '',
    this.languages = const [],
    this.originCountry = const [],
    this.genres = const [],
    this.createdBy = const [],
    this.networks = const [],
    this.seasons = const [],
    this.lastEpisodeToAir,
    this.nextEpisodeToAir,
    this.productionCompanies = const [],
    this.productionCountries = const [],
    this.spokenLanguages = const [],
    this.adult = false,
  });

  final int id;
  final String name;
  final String originalName;
  final String overview;
  final String tagline;
  final String status;
  final String type;
  final String? firstAirDate;
  final String? lastAirDate;
  final bool inProduction;
  final List<int> episodeRunTime;
  final int numberOfSeasons;
  final int numberOfEpisodes;
  final double voteAverage;
  final int voteCount;
  final double popularity;
  final String? posterUrl;
  final String? backdropUrl;
  final String? homepage;
  final String originalLanguage;
  final List<String> languages;
  final List<String> originCountry;
  final List<Genre> genres;
  final List<TvCreator> createdBy;
  final List<TvNetwork> networks;
  final List<TvSeason> seasons;
  final TvEpisodeSummary? lastEpisodeToAir;
  final TvEpisodeSummary? nextEpisodeToAir;
  final List<ProductionCompany> productionCompanies;
  final List<ProductionCountry> productionCountries;
  final List<SpokenLanguage> spokenLanguages;
  final bool adult;

  static const String endedStatus = 'ended';

  String? get firstAirYear => extractIsoYear(firstAirDate);

  bool get isEnded => status.trim().toLowerCase() == endedStatus;

  int? get finaleSeasonNumber {
    final lastEp = lastEpisodeToAir;
    if (lastEp == null || !lastEp.isFinale || lastEp.seasonNumber <= 0) {
      return null;
    }
    return lastEp.seasonNumber;
  }

  bool get hasSeasonsContent =>
      seasons.isNotEmpty ||
      lastEpisodeToAir != null ||
      nextEpisodeToAir != null;

  int? get firstEpisodeRuntime {
    for (final minutes in episodeRunTime) {
      if (minutes > 0) return minutes;
    }
    return null;
  }

  int? get primaryEpisodeRuntime {
    final first = firstEpisodeRuntime;
    if (first != null) return first;
    final lastEpRuntime = lastEpisodeToAir?.runtime;
    if (lastEpRuntime != null && lastEpRuntime > 0) {
      return lastEpRuntime;
    }
    return null;
  }

  bool get isRuntimeFromLastEpisode =>
      firstEpisodeRuntime == null && primaryEpisodeRuntime != null;

  /// Displayable seasons filtered to exclude empty 0-episode entries when
  /// aired seasons exist, ordered with regular seasons ascending ahead of
  /// Specials (`seasonNumber == 0`).
  List<TvSeason> get orderedDisplaySeasons {
    final nonEmpty = seasons.where((s) => s.episodeCount > 0).toList();
    final source = nonEmpty.isNotEmpty
        ? nonEmpty
        : List<TvSeason>.from(seasons);
    source.sort((a, b) {
      if (a.seasonNumber == 0 && b.seasonNumber != 0) return 1;
      if (a.seasonNumber != 0 && b.seasonNumber == 0) return -1;
      final bySeason = a.seasonNumber.compareTo(b.seasonNumber);
      return bySeason != 0 ? bySeason : a.id.compareTo(b.id);
    });
    return List<TvSeason>.unmodifiable(source);
  }

  @override
  List<Object?> get props => [
    id,
    name,
    originalName,
    overview,
    tagline,
    status,
    type,
    firstAirDate,
    lastAirDate,
    inProduction,
    episodeRunTime,
    numberOfSeasons,
    numberOfEpisodes,
    voteAverage,
    voteCount,
    popularity,
    posterUrl,
    backdropUrl,
    homepage,
    originalLanguage,
    languages,
    originCountry,
    genres,
    createdBy,
    networks,
    seasons,
    lastEpisodeToAir,
    nextEpisodeToAir,
    productionCompanies,
    productionCountries,
    spokenLanguages,
    adult,
  ];
}
