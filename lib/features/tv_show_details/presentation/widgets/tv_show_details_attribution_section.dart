import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/formatters/string_helpers.dart';
import 'package:popular_movies/core/widgets/details/media_details_attribution_card.dart';

import '../../domain/entities/tv_show_details.dart';

abstract final class TvShowDetailsAttributionSection {
  static List<MediaAttributionItem> buildItems(
    BuildContext context, {
    required List<TvCreator> createdBy,
    required List<TvNetwork> networks,
    required List<ProductionCompany> productionCompanies,
    required List<SpokenLanguage> spokenLanguages,
    required String originalLanguage,
  }) {
    final colors = context.colors;

    final creatorNames = joinNonEmpty(createdBy.map((c) => c.name));
    final networkNames = joinNonEmpty(networks.map((n) => n.name));
    final languageLabel = resolveJoinedLanguageLabel(
      spokenLanguages.map((lang) => lang.displayLabel),
      originalLanguage,
    );
    final companiesItem = MediaDetailsAttributionCard.productionCompaniesItem(
      context,
      productionCompanies,
    );

    return [
      if (creatorNames.isNotEmpty)
        MediaAttributionItem(
          icon: Icons.person_outline_rounded,
          iconColor: colors.governorBayApprox,
          label: AppString.createdByLabel,
          value: creatorNames,
        ),
      if (networkNames.isNotEmpty)
        MediaAttributionItem(
          icon: Icons.live_tv_rounded,
          iconColor: colors.rhinoApprox,
          label: AppString.networksLabel,
          value: networkNames,
        ),
      if (languageLabel.isNotEmpty)
        MediaAttributionItem(
          icon: Icons.translate_rounded,
          iconColor: colors.rhinoApprox,
          label: AppString.languageLabel,
          value: languageLabel,
        ),
      ?companiesItem,
    ];
  }
}
