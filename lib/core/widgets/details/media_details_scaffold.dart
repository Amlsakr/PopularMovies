import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:popular_movies/core/router/app_routes.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

import 'details_header_icon_button.dart';
import 'media_details_content_constraint.dart';

SystemUiOverlayStyle detailsStatusBarStyle({
  required bool useLightStatusIcons,
}) => SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarBrightness: useLightStatusIcons
      ? Brightness.dark
      : Brightness.light,
  statusBarIconBrightness: useLightStatusIcons
      ? Brightness.light
      : Brightness.dark,
);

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
}) async {
  if (bloc is BlocBase<S> && bloc.isClosed) return;

  final completer = Completer<void>();
  var sawInProgress = isInProgress == null || isInProgress(bloc.state);
  late final StreamSubscription<S> subscription;

  subscription = bloc.stream.listen(
    (state) {
      if (isInProgress != null && isInProgress(state)) {
        sawInProgress = true;
      }
      if (!completer.isCompleted && sawInProgress && isDone(state)) {
        completer.complete();
      }
    },
    onDone: () {
      if (!completer.isCompleted) {
        completer.complete();
      }
    },
    onError: (_, _) {
      if (!completer.isCompleted) {
        completer.complete();
      }
    },
  );

  trigger();
  await completer.future;
  await subscription.cancel();
}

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

    return Positioned(
      top: topInset + dimens.dim12,
      left: dimens.dim24,
      right: dimens.dim24,
      child: MediaDetailsContentConstraint(
        horizontalInset: dimens.dim24,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            DetailsHeaderIconButton(
              tooltip: backTooltip,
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
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return DetailsHeaderIconButton(
      tooltip: AppString.toggleFavorite,
      toggled: isFavorite,
      onTap: onTap,
      child: AnimatedSwitcher(
        duration: reduceMotion
            ? Duration.zero
            : AppConstants.iconSwitchDuration,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey<bool>(isFavorite),
          size: dimens.dim20,
          color: isFavorite ? colors.crimsonApprox : colors.scrimForeground,
        ),
      ),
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
        : AnnotatedRegion<SystemUiOverlayStyle>(
            value: detailsStatusBarStyle(useLightStatusIcons: statusIcons),
            child: body,
          );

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
