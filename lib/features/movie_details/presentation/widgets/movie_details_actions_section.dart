import 'package:flutter/material.dart';
import 'package:popular_movies/core/widgets/details/media_details_actions_bar.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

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
    final locale = AppLocalizations.of(context)!;
    return MediaDetailsActionsBar(
      mediaId: movieId,
      title: title,
      fallbackTitle: locale.movieDetailsTitle,
      homepage: homepage,
      fallbackWebPrefix: locale.tmdbMovieWebPrefix,
      primaryLabel: locale.visitHomepage,
      primaryIcon: Icons.open_in_new_rounded,
      shareTooltip: locale.shareMovie,
      copiedMessage: locale.linkCopiedToClipboard,
    );
  }
}
