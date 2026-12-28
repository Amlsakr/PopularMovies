import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/extensions/snackbar_extension.dart';
import 'package:popular_movies/core/widgets/glass_circle_button.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class FavoriteToggleBadge extends StatelessWidget {
  const FavoriteToggleBadge({
    super.key,
    required this.isFavorite,
    required this.onTap,
    required this.size,
    required this.iconSize,
    this.inactiveColor,
    this.switchDuration = AppConstants.favoriteSwitchDuration,
    this.showBorder = false,
    this.usePressScale = false,
    this.tooltip,
    this.semanticLabel,
  });

  final bool isFavorite;
  final VoidCallback onTap;
  final double size;
  final double iconSize;
  final Color? inactiveColor;
  final Duration switchDuration;
  final bool showBorder;
  final bool usePressScale;
  final String? tooltip;
  final String? semanticLabel;

  void _handleTap(BuildContext context) {
    final willBeFavorite = !isFavorite;
    onTap();
    if (!willBeFavorite) return;
    try {
      final authState = context.read<AuthCubit>().state;
      final isLocalOnly =
          !authState.isAuthenticated &&
          authState.status != AuthStatus.initial &&
          authState.status != AuthStatus.authorizing;
      if (isLocalOnly) {
        final locale = AppLocalizations.of(context);
        if (locale != null) {
          context.showSnack(locale.guestFavoriteSavedLocally);
        }
      }
    } on ProviderNotFoundException {
      // Safe no-op in isolated widget tests without AuthCubit.
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final color = isFavorite
        ? colors.crimsonApprox
        : (inactiveColor ?? colors.scrimForeground);

    return GlassCircleButton(
      size: size,
      onTap: () => _handleTap(context),
      showBorder: showBorder,
      usePressScale: usePressScale,
      pressScale: AppConstants.iconButtonPressScale,
      tooltip: tooltip,
      semanticLabel: semanticLabel,
      toggled: isFavorite,
      child: AnimatedSwitcher(
        duration: reduceMotion ? Duration.zero : switchDuration,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey<bool>(isFavorite),
          size: iconSize,
          color: color,
        ),
      ),
    );
  }
}
