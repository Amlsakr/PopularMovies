import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/auth_button.dart';

import '../../domain/entities/tmdb_account.dart';
import '../cubit/auth_cubit.dart';

Future<void> showAccountProfileSheet(BuildContext context) {
  final authCubit = context.read<AuthCubit>();
  unawaited(authCubit.refreshAccountIfNeeded());
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) => BlocProvider<AuthCubit>.value(
      value: authCubit,
      child: const AccountProfileSheet(),
    ),
  );
}

class AccountProfileSheet extends StatelessWidget {
  const AccountProfileSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          !current.isAuthenticated &&
          !current.isGuest,
      listener: (context, _) {
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        }
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        buildWhen: (previous, current) =>
            previous.isAuthenticated != current.isAuthenticated ||
            previous.account != current.account ||
            previous.isAccountLoading != current.isAccountLoading ||
            previous.accountErrorMessage != current.accountErrorMessage,
        builder: (context, state) {
          final authCubit = context.read<AuthCubit>();
          final account = state.account;

          return SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                dimens.dim24,
                dimens.dim12,
                dimens.dim24,
                dimens.dim24,
              ),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(dimens.dim28),
                ),
                border: Border(
                  top: BorderSide(
                    color: colors.outlineVariant,
                    width: dimens.dim1,
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: dimens.dim40,
                    height: dimens.dim4,
                    decoration: BoxDecoration(
                      color: colors.outlineVariant,
                      borderRadius: BorderRadius.circular(dimens.dim2),
                    ),
                  ),
                  SizedBox(height: dimens.dim24),
                  if (state.isAuthenticated) ...[
                    _AccountAvatar(account: account),
                    SizedBox(height: dimens.dim16),
                    Text(
                      account?.displayName ?? AppString.authTmdbAccountTitle,
                      style: typography.largeSemiBold.copyWith(
                        color: colors.mirageApprox,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (account != null && account.username.isNotEmpty) ...[
                      SizedBox(height: dimens.dim4),
                      Text(
                        '@${account.username}',
                        style: typography.smallRegular.copyWith(
                          color: colors.mutedText,
                        ),
                      ),
                    ] else if (state.isAccountLoading) ...[
                      SizedBox(height: dimens.dim8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: dimens.dim14,
                            height: dimens.dim14,
                            child: CircularProgressIndicator(
                              strokeWidth: dimens.dim2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                colors.governorBayApprox,
                              ),
                            ),
                          ),
                          SizedBox(width: dimens.dim8),
                          Text(
                            AppString.authLoadingAccountDetails,
                            style: typography.xSmallRegular.copyWith(
                              color: colors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ] else if (state.accountErrorMessage != null) ...[
                      SizedBox(height: dimens.dim8),
                      Text(
                        state.accountErrorMessage!,
                        style: typography.xSmallRegular.copyWith(
                          color: colors.mutedText,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      TextButton.icon(
                        onPressed: authCubit.refreshAccountDetails,
                        icon: Icon(
                          Icons.refresh_rounded,
                          size: dimens.dim16,
                          color: colors.governorBayApprox,
                        ),
                        label: Text(
                          AppString.retry,
                          style: typography.xSmallSemiBold.copyWith(
                            color: colors.governorBayApprox,
                          ),
                        ),
                      ),
                    ],
                    SizedBox(height: dimens.dim12),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: dimens.dim12,
                        vertical: dimens.dim6,
                      ),
                      decoration: BoxDecoration(
                        color: colors.governorBayApprox,
                        borderRadius: BorderRadius.circular(dimens.dim20),
                      ),
                      child: Text(
                        AppString.authSignedInWithTmdb,
                        style: typography.xSmallSemiBold.copyWith(
                          color: colorScheme.onSecondary,
                        ),
                      ),
                    ),
                    SizedBox(height: dimens.dim24),
                    AuthButton(
                      label: AppString.authSignOut,
                      icon: Icons.logout_rounded,
                      background: colors.shirazApprox,
                      foreground: colorScheme.onPrimary,
                      onPressed: () {
                        Navigator.of(context).pop();
                        unawaited(authCubit.logout());
                      },
                    ),
                  ] else ...[
                    Container(
                      width: dimens.dim64,
                      height: dimens.dim64,
                      decoration: BoxDecoration(
                        color: colors.surfaceContainer,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.outlineVariant,
                          width: dimens.dim1,
                        ),
                      ),
                      child: Icon(
                        Icons.person_outline_rounded,
                        size: dimens.dim32,
                        color: colors.mutedText,
                      ),
                    ),
                    SizedBox(height: dimens.dim16),
                    Text(
                      AppString.authBrowsingAsGuest,
                      style: typography.largeSemiBold.copyWith(
                        color: colors.mirageApprox,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: dimens.dim6),
                    Text(
                      AppString.authGuestProfileHint,
                      style: typography.smallRegular.copyWith(
                        color: colors.mutedText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: dimens.dim24),
                    AuthButton(
                      label: AppString.authSignInWithTmdb,
                      icon: Icons.login_rounded,
                      background: colors.shirazApprox,
                      foreground: colorScheme.onPrimary,
                      onPressed: () {
                        Navigator.of(context).pop();
                        unawaited(authCubit.signInFromGuest());
                      },
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AccountAvatar extends StatelessWidget {
  const _AccountAvatar({required this.account});

  final TmdbAccount? account;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final avatarUrl = account?.avatarUrl;
    final size = dimens.dim64;

    if (avatarUrl == null || avatarUrl.isEmpty) {
      return _InitialAvatar(initial: account?.initial ?? 'U', size: size);
    }

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: avatarUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, _) => Container(
          width: size,
          height: size,
          color: colors.surfaceContainer,
        ),
        errorWidget: (_, _, _) =>
            _InitialAvatar(initial: account?.initial ?? 'U', size: size),
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({required this.initial, required this.size});

  final String initial;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final colorScheme = Theme.of(context).colorScheme;
    final typography = context.typography;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.governorBayApprox,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: typography.xxLargeBold.copyWith(color: colorScheme.onSecondary),
      ),
    );
  }
}
