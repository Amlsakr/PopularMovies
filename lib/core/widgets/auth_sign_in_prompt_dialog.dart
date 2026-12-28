import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

/// Returns `true` when the user is signed in (or when `AuthCubit` is absent in
/// isolated widget tests). Otherwise shows the localized Watchlist sign-in
/// prompt dialog and returns `false`.
bool ensureAuthenticatedForWatchlist(BuildContext context) {
  try {
    final authState = context.read<AuthCubit>().state;
    if (!authState.isAuthenticated) {
      final locale = AppLocalizations.of(context)!;
      unawaited(
        showSignInPromptDialog(
          context,
          title: locale.watchlistSignInTitle,
          body: locale.watchlistSignInBody,
        ),
      );
      return false;
    }
  } on ProviderNotFoundException {
    // Allow isolated widget tests without AuthCubit.
  }
  return true;
}

/// Prompts a guest/logged-out user to sign in with TMDB before performing an
/// authenticated-only action such as viewing or modifying Watchlist.
Future<void> showSignInPromptDialog(
  BuildContext context, {
  required String title,
  required String body,
}) async {
  final locale = AppLocalizations.of(context)!;
  final colors = context.colors;
  final typography = context.typography;
  final colorScheme = Theme.of(context).colorScheme;

  final shouldSignIn = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: colorScheme.surface,
      title: Text(
        title,
        style: typography.largeSemiBold.copyWith(color: colors.mirageApprox),
      ),
      content: Text(
        body,
        style: typography.smallRegular.copyWith(color: colors.rhinoApprox),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(
            locale.cancel,
            style: typography.smallSemiBold.copyWith(color: colors.mutedText),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: colors.governorBayApprox,
            foregroundColor: colorScheme.onSecondary,
          ),
          child: Text(locale.signIn),
        ),
      ],
    ),
  );

  if (shouldSignIn == true && context.mounted) {
    try {
      final authCubit = context.read<AuthCubit>();
      if (authCubit.state.status == AuthStatus.guest) {
        unawaited(authCubit.signInFromGuest());
      } else {
        unawaited(authCubit.signInWithTmdb());
      }
    } on ProviderNotFoundException {
      // Safe no-op in isolated widget tests without AuthCubit.
    }
  }
}
