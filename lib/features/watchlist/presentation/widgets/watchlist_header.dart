import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/media_collection_header.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class WatchlistHeader extends StatelessWidget {
  const WatchlistHeader({
    super.key,
    required this.selectedMediaType,
    required this.onMediaTypeSelected,
    this.showBackButton = false,
  });

  final MediaType selectedMediaType;
  final ValueChanged<MediaType> onMediaTypeSelected;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = AppLocalizations.of(context)!;

    return MediaCollectionHeader(
      eyebrowIcon: Icons.bookmark_rounded,
      eyebrowIconColor: colors.governorBayApprox,
      eyebrowLabel: locale.watchlistEyebrow,
      title: locale.yourWatchlistTitle,
      mediaTypeSemanticLabel: locale.watchlistMediaTypeLabel,
      selectedMediaType: selectedMediaType,
      onMediaTypeSelected: onMediaTypeSelected,
      moviesChipKey: const ValueKey<String>('watchlist_chip_movies'),
      tvChipKey: const ValueKey<String>('watchlist_chip_tv'),
      showBackButton: showBackButton,
    );
  }
}
