import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/media_collection_header.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class FavoritesHeader extends StatelessWidget {
  const FavoritesHeader({
    super.key,
    required this.selectedMediaType,
    required this.onMediaTypeSelected,
  });

  final MediaType selectedMediaType;
  final ValueChanged<MediaType> onMediaTypeSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = AppLocalizations.of(context)!;

    return MediaCollectionHeader(
      eyebrowIcon: Icons.favorite_rounded,
      eyebrowIconColor: colors.crimsonApprox,
      eyebrowLabel: locale.favoritesEyebrow,
      title: locale.yourFavoritesTitle,
      mediaTypeSemanticLabel: locale.favoritesMediaTypeLabel,
      selectedMediaType: selectedMediaType,
      onMediaTypeSelected: onMediaTypeSelected,
      moviesChipKey: const ValueKey<String>('favorites_chip_movies'),
      tvChipKey: const ValueKey<String>('favorites_chip_tv'),
    );
  }
}
