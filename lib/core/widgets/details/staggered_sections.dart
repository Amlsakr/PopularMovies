import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/entrance.dart';

import 'package:popular_movies/core/widgets/app_content_constraint.dart';

/// A single content section inside a details screen's staggered column.
class DetailsSection {
  const DetailsSection({
    required this.id,
    required this.child,
    this.visible = true,
    this.gapBefore,
  });

  final String id;
  final Widget child;
  final bool visible;
  final double? gapBefore;
}

/// Renders visible [sections] inside a centered max-width column, inserting
/// vertical gaps and staggered [Entrance] animations keyed by section [id].
class StaggeredSections extends StatelessWidget {
  const StaggeredSections({super.key, required this.sections});

  final List<DetailsSection> sections;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final visibleSections = [
      for (final section in sections)
        if (section.visible) section,
    ];

    return AppContentConstraint(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < visibleSections.length; i++) ...[
            SizedBox(height: visibleSections[i].gapBefore ?? dimens.dim16),
            Entrance(
              key: ValueKey<String>(visibleSections[i].id),
              delay: AppConstants.entranceStep * (i + 1),
              offset: AppConstants.detailsEntranceOffset,
              child: visibleSections[i].child,
            ),
          ],
        ],
      ),
    );
  }
}
