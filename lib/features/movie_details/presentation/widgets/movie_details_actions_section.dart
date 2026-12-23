import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/widgets/details/media_details_actions_bar.dart';

class MovieDetailsActionsSection extends StatelessWidget {
  const MovieDetailsActionsSection({
    super.key,
    required this.movieId,
    required this.title,
    this.homepage,
  });

  final int movieId;
  final String title;
  final String? homepage;

  @override
  Widget build(BuildContext context) {
    return MediaDetailsActionsBar(
      mediaId: movieId,
      title: title,
      fallbackTitle: AppString.movieDetailsTitle,
      homepage: homepage,
      fallbackWebPrefix: AppString.tmdbMovieWebPrefix,
      primaryLabel: AppString.visitHomepage,
      primaryIcon: Icons.open_in_new_rounded,
      shareTooltip: AppString.shareMovie,
      copiedMessage: AppString.linkCopiedToClipboard,
    );
  }
}
