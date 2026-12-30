import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/utils/extensions/context_extensions.dart';
import 'package:popular_movies/core/widgets/details/media_details_actions_bar.dart';
import 'package:popular_movies/features/auth/presentation/widgets/auth_sign_in_prompt_dialog.dart';
import 'package:popular_movies/features/watchlist/domain/entities/watchlist_media.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_state.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

/// Shared Watchlist + Share + Homepage actions section for Movie and TV Details.
class MediaDetailsWatchlistActionsSection extends StatelessWidget {
  const MediaDetailsWatchlistActionsSection({
    super.key,
    required this.mediaType,
    required this.mediaId,
    required this.title,
    required this.fallbackTitle,
    required this.fallbackWebPrefix,
    required this.shareTooltip,
    required this.watchlistItem,
    this.homepage,
  });

  final MediaType mediaType;
  final int mediaId;
  final String title;
  final String fallbackTitle;
  final String fallbackWebPrefix;
  final String shareTooltip;
  final String? homepage;
  final WatchlistMedia watchlistItem;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    final watchlistCubit = context.maybeRead<WatchlistCubit>();

    if (watchlistCubit == null) {
      return MediaDetailsActionsBar(
        mediaId: mediaId,
        title: title,
        fallbackTitle: fallbackTitle,
        homepage: homepage,
        fallbackWebPrefix: fallbackWebPrefix,
        primaryLabel: locale.addToWatchlist,
        primaryIcon: Icons.bookmark_border_rounded,
        shareTooltip: shareTooltip,
        showSecondaryHomepageButton: true,
        secondaryTooltip: locale.visitHomepage,
      );
    }

    return BlocSelector<WatchlistCubit, WatchlistState, bool>(
      selector: (state) => state.isInWatchlist(mediaType, mediaId),
      builder: (context, isInWatchlist) {
        return MediaDetailsActionsBar(
          mediaId: mediaId,
          title: title,
          fallbackTitle: fallbackTitle,
          homepage: homepage,
          fallbackWebPrefix: fallbackWebPrefix,
          primaryLabel: isInWatchlist
              ? locale.inWatchlist
              : locale.addToWatchlist,
          primaryIcon: isInWatchlist
              ? Icons.bookmark_rounded
              : Icons.bookmark_border_rounded,
          primaryToggled: isInWatchlist,
          onPrimaryPressed: () {
            if (!ensureAuthenticatedForWatchlist(context)) return;
            unawaited(
              watchlistCubit.toggleWatchlist(
                mediaType: mediaType,
                mediaId: mediaId,
                item: watchlistItem,
              ),
            );
          },
          showSecondaryHomepageButton: true,
          secondaryTooltip: locale.visitHomepage,
          shareTooltip: shareTooltip,
        );
      },
    );
  }
}
