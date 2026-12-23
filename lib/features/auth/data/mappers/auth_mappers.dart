import 'package:popular_movies/core/network/tmdb_image_url.dart';

import '../../domain/entities/tmdb_account.dart';
import '../models/tmdb_account_model.dart';

extension TmdbAccountModelMapper on TmdbAccountModel {
  TmdbAccount toEntity() => TmdbAccount(
    id: id,
    username: username,
    name: name,
    avatarUrl: resolveTmdbImageUrl(avatar?.tmdb?.avatarPath),
  );
}
