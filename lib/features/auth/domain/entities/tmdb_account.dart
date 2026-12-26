import 'package:characters/characters.dart';
import 'package:equatable/equatable.dart';

class TmdbAccount extends Equatable {
  const TmdbAccount({
    required this.id,
    required this.username,
    required this.name,
    this.avatarUrl,
  });

  final int id;
  final String username;
  final String name;
  final String? avatarUrl;

  String get displayName =>
      name.trim().isNotEmpty ? name.trim() : username.trim();

  String get initial {
    final source = displayName.trim();
    return source.isEmpty ? '' : source.characters.first.toUpperCase();
  }

  @override
  List<Object?> get props => [id, username, name, avatarUrl];
}
