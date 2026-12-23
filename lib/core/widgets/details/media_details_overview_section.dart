import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

import 'media_details_section_header.dart';
import 'media_details_surface_card.dart';

class MediaDetailsOverviewSection extends StatelessWidget {
  const MediaDetailsOverviewSection({
    super.key,
    required this.overview,
    required this.emptyPlaceholder,
  });

  final String overview;
  final String emptyPlaceholder;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final hasOverview = overview.trim().isNotEmpty;

    return MediaDetailsSurfaceCard(
      padding: EdgeInsets.all(dimens.dim16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const MediaDetailsSectionHeader(
            icon: Icons.auto_stories_outlined,
            title: AppString.overviewHeading,
          ),
          SizedBox(height: dimens.dim12),
          Text(
            hasOverview ? overview.trim() : emptyPlaceholder,
            style: typography.smallRegular.copyWith(
              color: hasOverview ? colors.rhinoApprox : colors.mutedText,
              height: AppConstants.bodyLineHeight,
            ),
          ),
        ],
      ),
    );
  }
}
