import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:popular_movies/core/router/app_routes.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/bloc_refresh_helper.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/widgets/app_annotated_region.dart';
import 'package:popular_movies/core/widgets/app_content_constraint.dart';
import 'package:popular_movies/core/widgets/favorite_toggle_badge.dart';
import 'package:popular_movies/core/widgets/glass_circle_button.dart';

import '../../../l10n/app_localizations.dart';

/// Navigates back from a details screen, falling back to [AppRoutes.home]
/// when the screen was opened directly (e.g. via deep link) with no back stack.
void handleDetailsBack(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.home);
  }
}

/// Triggers [trigger] and completes when [bloc] emits a state matching [isDone]
/// or closes, preventing dangling futures when navigating away mid-refresh.
Future<void> waitForDetailsRefresh<S>(
  StateStreamable<S> bloc, {
  required bool Function(S state) isDone,
  required VoidCallback trigger,
  bool Function(S state)? isInProgress,
}) => waitForBlocRefresh(
  bloc,
  isDone: isDone,
  trigger: trigger,
  isInProgress: isInProgress,
);

class DetailsFloatingHeader extends StatelessWidget {
  const DetailsFloatingHeader({
    super.key,
    required this.backTooltip,
    required this.onBack,
    this.favoriteButton,
  });

  final String backTooltip;
  final VoidCallback onBack;
  final Widget? favoriteButton;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final topInset = MediaQuery.paddingOf(context).top;

    return PositionedDirectional(
      top: topInset + dimens.dim12,
      start: dimens.dim24,
      end: dimens.dim24,
      child: AppContentConstraint(
        horizontalInset: dimens.dim24,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GlassCircleButton(
              size: dimens.dim40,
              tooltip: backTooltip,
              showBorder: true,
              usePressScale: true,
              pressScale: AppConstants.iconButtonPressScale,
              onTap: onBack,
              child: Icon(
                Icons.arrow_back_rounded,
                size: dimens.dim20,
                color: colors.scrimForeground,
              ),
            ),
            ?favoriteButton,
          ],
        ),
      ),
    );
  }
}

class DetailsFavoriteToggleButton extends StatelessWidget {
  const DetailsFavoriteToggleButton({
    super.key,
    required this.isFavorite,
    required this.onTap,
  });

  final bool isFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final locale = AppLocalizations.of(context)!;
    return FavoriteToggleBadge(
      isFavorite: isFavorite,
      onTap: onTap,
      size: dimens.dim40,
      iconSize: dimens.dim20,
      inactiveColor: colors.scrimForeground,
      switchDuration: AppConstants.iconSwitchDuration,
      showBorder: true,
      usePressScale: true,
      tooltip: locale.toggleFavorite,
    );
  }
}

class MediaDetailsScaffold extends StatelessWidget {
  const MediaDetailsScaffold({
    super.key,
    required this.backTooltip,
    required this.onBack,
    required this.body,
    this.useLightStatusIcons,
    this.favoriteButton,
  });

  final bool? useLightStatusIcons;
  final String backTooltip;
  final VoidCallback onBack;
  final Widget body;
  final Widget? favoriteButton;

  @override
  Widget build(BuildContext context) {
    final statusIcons = useLightStatusIcons;
    final content = statusIcons == null
        ? body
        : AppAnnotatedRegion(useLightIcons: statusIcons, child: body);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          content,
          DetailsFloatingHeader(
            backTooltip: backTooltip,
            onBack: onBack,
            favoriteButton: favoriteButton,
          ),
        ],
      ),
    );
  }
}
