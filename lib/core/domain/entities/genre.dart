import 'package:equatable/equatable.dart';

class Genre extends Equatable {
  const Genre({required this.id, required this.name});

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

List<String> extractGenreNames(Iterable<Genre> genres) => [
  for (final genre in genres)
    if (genre.name.trim().isNotEmpty) genre.name.trim(),
];
