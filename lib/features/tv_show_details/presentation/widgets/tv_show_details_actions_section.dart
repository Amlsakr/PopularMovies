import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/widgets/auth_sign_in_prompt_dialog.dart';
import 'package:popular_movies/core/widgets/details/media_details_actions_bar.dart';
import 'package:popular_movies/features/watchlist/domain/entities/watchlist_media.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_state.dart';

import '../../../../l10n/app_localizations.dart';

class TvShowDetailsActionsSection extends StatelessWidget {
  const TvShowDetailsActionsSection({
    super.key,
    required this.tvId,
    required this.title,
    this.homepage,
    this.watchlistItem,
  });

  final int tvId;
  final String title;
  final String? homepage;
  final WatchlistMedia? watchlistItem;

  void _onWatchlistPressed(BuildContext context) {
    if (!ensureAuthenticatedForWatchlist(context)) return;

    try {
      unawaited(
        context.read<WatchlistCubit>().toggleWatchlist(
          mediaType: MediaType.tv,
          mediaId: tvId,
          item: watchlistItem,
        ),
      );
    } on ProviderNotFoundException {
      // Safe fallback in isolated widget tests without WatchlistCubit.
    }
  }

  @override
  Widget build(BuildContext context) {
    WatchlistCubit? watchlistCubit;
    try {
      watchlistCubit = context.read<WatchlistCubit>();
    } on ProviderNotFoundException {
      watchlistCubit = null;
    }

    if (watchlistCubit == null) {
      return _buildBar(context, isInWatchlist: false);
    }

    return BlocSelector<WatchlistCubit, WatchlistState, bool>(
      selector: (state) => state.isInWatchlist(MediaType.tv, tvId),
      builder: (context, isInWatchlist) =>
          _buildBar(context, isInWatchlist: isInWatchlist),
    );
  }

  Widget _buildBar(BuildContext context, {required bool isInWatchlist}) {
    final locale = AppLocalizations.of(context)!;
    return MediaDetailsActionsBar(
      mediaId: tvId,
      title: title,
      fallbackTitle: locale.tvShowDetailsTitle,
      homepage: homepage,
      fallbackWebPrefix: locale.tmdbTvWebPrefix,
      primaryLabel: isInWatchlist ? locale.inWatchlist : locale.addToWatchlist,
      primaryIcon: isInWatchlist
          ? Icons.bookmark_added_rounded
          : Icons.bookmark_add_outlined,
      primaryToggled: isInWatchlist,
      onPrimaryPressed: () => _onWatchlistPressed(context),
      showSecondaryHomepageButton: true,
      shareTooltip: locale.shareTvShow,
      copiedMessage: locale.tvLinkCopiedToClipboard,
    );
  }
}
