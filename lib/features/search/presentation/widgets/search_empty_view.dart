import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/app_status_view.dart';

import '../../../../l10n/app_localizations.dart';

class SearchEmptyView extends StatelessWidget {
  const SearchEmptyView({
    super.key,
    required this.hasActiveFilters,
    required this.onResetTap,
  });

  final bool hasActiveFilters;
  final VoidCallback onResetTap;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final locale = AppLocalizations.of(context)!;

    return AppStatusView(
      icon: Icons.search_off_rounded,
      iconColor: context.colors.governorBayApprox,
      title: locale.noSearchResultsTitle,
      message: locale.noSearchResultsSubtitle,
      messageHeight: 1.4,
      actionLabel: hasActiveFilters ? locale.resetFilters : null,
      onAction: hasActiveFilters ? onResetTap : null,
      actionHorizontalPadding: dimens.dim24,
      actionVerticalPadding: dimens.dim10,
      scrollable: true,
    );
  }
}
