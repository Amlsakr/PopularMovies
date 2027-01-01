import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/extensions/context_extensions.dart';
import 'package:popular_movies/core/utils/extensions/snackbar_extension.dart';
import 'package:popular_movies/core/widgets/animated_glass_toggle_badge.dart';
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
    final authCubit = context.maybeRead<AuthCubit>();
    if (authCubit == null) return;
    final authState = authCubit.state;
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
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = isFavorite
        ? colors.crimsonApprox
        : (inactiveColor ?? colors.scrimForeground);

    return AnimatedGlassToggleBadge(
      isActive: isFavorite,
      activeIcon: Icons.favorite_rounded,
      inactiveIcon: Icons.favorite_border_rounded,
      color: color,
      size: size,
      iconSize: iconSize,
      onTap: () => _handleTap(context),
      switchDuration: switchDuration,
      showBorder: showBorder,
      usePressScale: usePressScale,
      tooltip: tooltip,
      semanticLabel: semanticLabel,
    );
  }
}
