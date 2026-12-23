import 'package:equatable/equatable.dart';

class ProductionCompany extends Equatable {
  const ProductionCompany({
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

class ProductionCountry extends Equatable {
  const ProductionCountry({required this.iso31661, required this.name});

  final String iso31661;
  final String name;

  @override
  List<Object?> get props => [iso31661, name];
}

class SpokenLanguage extends Equatable {
  const SpokenLanguage({
    required this.englishName,
    required this.iso6391,
    required this.name,
  });

  final String englishName;
  final String iso6391;
  final String name;

  String get displayLabel {
    final trimmedEnglish = englishName.trim();
    return trimmedEnglish.isNotEmpty ? trimmedEnglish : name.trim();
  }

  @override
  List<Object?> get props => [englishName, iso6391, name];
}
