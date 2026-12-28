import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

class FavoriteMediaModel extends Equatable {
  const FavoriteMediaModel({
    required this.id,
    required this.mediaType,
    required this.title,
    this.overview = '',
    this.posterUrl,
    this.backdropUrl,
    this.releaseDate,
    this.voteAverage = 0.0,
    this.voteCount = 0,
    this.genreIds = const [],
    this.resolvedGenreIds = const [],
    this.resolvedGenreNames = const [],
    this.originalLanguage,
    this.runtimeMinutes,
    this.seasonsCount,
    required this.savedAtMillis,
    this.languageCode = '',
    this.owner = AppConstants.favoritesOwnerGuest,
  });

  final int id;
  final String mediaType;
  final String title;
  final String overview;
  final String? posterUrl;
  final String? backdropUrl;
  final String? releaseDate;
  final double voteAverage;
  final int voteCount;
  final List<int> genreIds;
  final List<int> resolvedGenreIds;
  final List<String> resolvedGenreNames;
  final String? originalLanguage;
  final int? runtimeMinutes;
  final int? seasonsCount;
  final int savedAtMillis;
  final String languageCode;
  final String owner;

  static String storageKey(MediaType type, int id) => '${type.name}_$id';

  static String scopedStorageKey(String owner, MediaType type, int id) =>
      '${owner}_${type.name}_$id';

  String get key => '${owner}_${mediaType}_$id';

  MediaType get parsedMediaType =>
      mediaType == MediaType.tv.name ? MediaType.tv : MediaType.movie;

  @override
  List<Object?> get props => [
    id,
    mediaType,
    title,
    overview,
    posterUrl,
    backdropUrl,
    releaseDate,
    voteAverage,
    voteCount,
    genreIds,
    resolvedGenreIds,
    resolvedGenreNames,
    originalLanguage,
    runtimeMinutes,
    seasonsCount,
    savedAtMillis,
    languageCode,
    owner,
  ];
}

class FavoriteMediaModelAdapter extends TypeAdapter<FavoriteMediaModel> {
  static const int typeIdValue = 1;

  @override
  int get typeId => typeIdValue;

  @override
  FavoriteMediaModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FavoriteMediaModel(
      id: (fields[0] as num?)?.toInt() ?? 0,
      mediaType: (fields[1] as String?) ?? MediaType.movie.name,
      title: (fields[2] as String?) ?? '',
      overview: (fields[3] as String?) ?? '',
      posterUrl: fields[4] as String?,
      backdropUrl: fields[5] as String?,
      releaseDate: fields[6] as String?,
      voteAverage: (fields[7] as num?)?.toDouble() ?? 0.0,
      voteCount: (fields[8] as num?)?.toInt() ?? 0,
      genreIds:
          (fields[9] as List?)?.whereType<int>().toList(growable: false) ??
          const [],
      resolvedGenreIds:
          (fields[10] as List?)?.whereType<int>().toList(growable: false) ??
          const [],
      resolvedGenreNames:
          (fields[11] as List?)?.whereType<String>().toList(growable: false) ??
          const [],
      originalLanguage: fields[12] as String?,
      runtimeMinutes: (fields[13] as num?)?.toInt(),
      seasonsCount: (fields[14] as num?)?.toInt(),
      savedAtMillis: (fields[15] as num?)?.toInt() ?? 0,
      languageCode: (fields[16] as String?) ?? '',
      owner: (fields[17] as String?) ?? AppConstants.favoritesOwnerGuest,
    );
  }

  @override
  void write(BinaryWriter writer, FavoriteMediaModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.mediaType)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.overview)
      ..writeByte(4)
      ..write(obj.posterUrl)
      ..writeByte(5)
      ..write(obj.backdropUrl)
      ..writeByte(6)
      ..write(obj.releaseDate)
      ..writeByte(7)
      ..write(obj.voteAverage)
      ..writeByte(8)
      ..write(obj.voteCount)
      ..writeByte(9)
      ..write(obj.genreIds)
      ..writeByte(10)
      ..write(obj.resolvedGenreIds)
      ..writeByte(11)
      ..write(obj.resolvedGenreNames)
      ..writeByte(12)
      ..write(obj.originalLanguage)
      ..writeByte(13)
      ..write(obj.runtimeMinutes)
      ..writeByte(14)
      ..write(obj.seasonsCount)
      ..writeByte(15)
      ..write(obj.savedAtMillis)
      ..writeByte(16)
      ..write(obj.languageCode)
      ..writeByte(17)
      ..write(obj.owner);
  }
}
