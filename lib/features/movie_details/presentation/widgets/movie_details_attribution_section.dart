import 'package:flutter/material.dart';
import 'package:popular_movies/core/domain/entities/media_metadata.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/details/media_details_attribution_card.dart';

import '../../../../l10n/app_localizations.dart';

abstract final class MovieDetailsAttributionSection {
  static List<MediaAttributionItem> buildItems(
    BuildContext context, {
    required String? collectionName,
    required List<ProductionCompany> productionCompanies,
  }) {
    final colors = context.colors;
    final trimmedCollection = collectionName?.trim() ?? '';
    final companiesItem = MediaDetailsAttributionCard.productionCompaniesItem(
      context,
      productionCompanies,
    );
    final locale = AppLocalizations.of(context)!;
    return [
      if (trimmedCollection.isNotEmpty)
        MediaAttributionItem(
          icon: Icons.collections_bookmark_outlined,
          iconColor: colors.governorBayApprox,
          label: locale.collectionLabel,
          value: trimmedCollection,
        ),
      ?companiesItem,
    ];
  }
}
