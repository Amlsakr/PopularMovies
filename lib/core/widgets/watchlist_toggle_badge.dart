import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/auth_sign_in_prompt_dialog.dart';
import 'package:popular_movies/core/widgets/glass_circle_button.dart';
import 'package:popular_movies/features/watchlist/domain/entities/watchlist_media.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_state.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

/// Bookmark toggle badge mirroring [FavoriteToggleBadge], backed by
/// [WatchlistCubit] and keyed by `(mediaType, mediaId)`.
class WatchlistToggleBadge extends StatelessWidget {
  const WatchlistToggleBadge({
    super.key,
    required this.mediaType,
    required this.mediaId,
    required this.size,
    required this.iconSize,
    this.item,
    this.title = '',
    this.inactiveColor,
    this.switchDuration = AppConstants.favoriteSwitchDuration,
    this.showBorder = false,
    this.usePressScale = false,
    this.tooltip,
    this.semanticLabel,
    this.onTapOverride,
  });

  final MediaType mediaType;
  final int mediaId;
  final WatchlistMedia? item;
  final String title;
  final double size;
  final double iconSize;
  final Color? inactiveColor;
  final Duration switchDuration;
  final bool showBorder;
  final bool usePressScale;
  final String? tooltip;
  final String? semanticLabel;
  final VoidCallback? onTapOverride;

  void _handleTap(BuildContext context) {
    if (onTapOverride != null) {
      onTapOverride!();
      return;
    }

    if (!ensureAuthenticatedForWatchlist(context)) return;

    unawaited(
      context.read<WatchlistCubit>().toggleWatchlist(
        mediaType: mediaType,
        mediaId: mediaId,
        item: item,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    WatchlistCubit? cubit;
    try {
      cubit = context.read<WatchlistCubit>();
    } on ProviderNotFoundException {
      cubit = null;
    }
    if (cubit == null) return const SizedBox.shrink();

    final colors = context.colors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final locale = AppLocalizations.of(context);

    return BlocSelector<WatchlistCubit, WatchlistState, bool>(
      selector: (state) => state.isInWatchlist(mediaType, mediaId),
      builder: (context, isInWatchlist) {
        final color = isInWatchlist
            ? colors.governorBayApprox
            : (inactiveColor ?? colors.scrimForeground);
        final displayTitle = title.isNotEmpty
            ? title
            : (locale?.notAvailable ?? '');
        final resolvedLabel =
            semanticLabel ??
            (locale != null
                ? (isInWatchlist
                      ? locale.removeFromWatchlistTitle(displayTitle)
                      : locale.addToWatchlistTitle(displayTitle))
                : null);

        return GlassCircleButton(
          size: size,
          onTap: () => _handleTap(context),
          showBorder: showBorder,
          usePressScale: usePressScale,
          pressScale: AppConstants.iconButtonPressScale,
          tooltip: tooltip,
          semanticLabel: resolvedLabel,
          toggled: isInWatchlist,
          child: AnimatedSwitcher(
            duration: reduceMotion ? Duration.zero : switchDuration,
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              isInWatchlist
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              key: ValueKey<bool>(isInWatchlist),
              size: iconSize,
              color: color,
            ),
          ),
        );
      },
    );
  }
}
