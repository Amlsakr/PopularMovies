import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/widgets/auth_sign_in_prompt_dialog.dart';
import 'package:popular_movies/core/widgets/details/media_details_actions_bar.dart';
import 'package:popular_movies/features/watchlist/domain/entities/watchlist_media.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_state.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class MovieDetailsActionsSection extends StatelessWidget {
  const MovieDetailsActionsSection({
    super.key,
    required this.movieId,
    required this.title,
    this.homepage,
    this.watchlistItem,
  });

  final int movieId;
  final String title;
  final String? homepage;
  final WatchlistMedia? watchlistItem;

  void _onWatchlistPressed(BuildContext context) {
    if (!ensureAuthenticatedForWatchlist(context)) return;

    try {
      unawaited(
        context.read<WatchlistCubit>().toggleWatchlist(
          mediaType: MediaType.movie,
          mediaId: movieId,
          item: watchlistItem,
        ),
      );
    } on ProviderNotFoundException {
      // Safe fallback in isolated widget tests.
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    WatchlistCubit? watchlistCubit;
    try {
      watchlistCubit = context.read<WatchlistCubit>();
    } on ProviderNotFoundException {
      watchlistCubit = null;
    }

    if (watchlistCubit == null) {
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

    return BlocSelector<WatchlistCubit, WatchlistState, bool>(
      selector: (state) => state.isInWatchlist(MediaType.movie, movieId),
      builder: (context, isInWatchlist) {
        return MediaDetailsActionsBar(
          mediaId: movieId,
          title: title,
          fallbackTitle: locale.movieDetailsTitle,
          homepage: homepage,
          fallbackWebPrefix: locale.tmdbMovieWebPrefix,
          primaryLabel: isInWatchlist
              ? locale.inWatchlist
              : locale.addToWatchlist,
          primaryIcon: isInWatchlist
              ? Icons.bookmark_added_rounded
              : Icons.bookmark_add_outlined,
          primaryToggled: isInWatchlist,
          onPrimaryPressed: () => _onWatchlistPressed(context),
          showSecondaryHomepageButton: true,
          shareTooltip: locale.shareMovie,
          copiedMessage: locale.linkCopiedToClipboard,
        );
      },
    );
  }
}
