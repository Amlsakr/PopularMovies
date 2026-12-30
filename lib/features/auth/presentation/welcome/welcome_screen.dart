import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/widgets/app_annotated_region.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/extensions/snackbar_extension.dart';
import 'package:popular_movies/core/widgets/auth_button.dart';
import 'package:popular_movies/core/widgets/entrance.dart';
import 'package:popular_movies/features/auth/presentation/welcome/welcome_subtitle.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import '../cubit/auth_cubit.dart';
import 'brand_logo.dart';
import 'guest_chip.dart';
import 'header_image.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  static const Duration _step = AppConstants.entranceStep;
  static const double _headerRatio = 402 / 812;

  int _lastShownErrorNonce = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _showPendingErrorIfAny(context.read<AuthCubit>().state);
    });
  }

  void _showPendingErrorIfAny(AuthState state) {
    final message = state.errorMessage;
    if (message == null || state.errorNonce <= _lastShownErrorNonce) return;
    _lastShownErrorNonce = state.errorNonce;

    final authCubit = context.read<AuthCubit>();
    final locale = AppLocalizations.of(context)!;
    context.showSnack(
      localizeMessage(message, locale),
      action: message == AppString.cleanupFailed
          ? null
          : SnackBarAction(
              label: locale.retry,
              onPressed: authCubit.retryLastAction,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final locale = AppLocalizations.of(context)!;

    return AppAnnotatedRegion(
      child: BlocListener<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            previous.errorNonce != current.errorNonce &&
            current.errorMessage != null,
        listener: (_, state) => _showPendingErrorIfAny(state),
        child: Scaffold(
          body: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  HeaderImage(height: constraints.maxHeight * _headerRatio),
                  SafeArea(
                    child: BlocBuilder<AuthCubit, AuthState>(
                      buildWhen: (previous, current) =>
                          previous.status != current.status ||
                          previous.activeAction != current.activeAction ||
                          previous.isAwaitingApproval !=
                              current.isAwaitingApproval ||
                          previous.showSignUpReturnPrompt !=
                              current.showSignUpReturnPrompt,
                      builder: (context, state) {
                        final authCubit = context.read<AuthCubit>();
                        final isSignInAuthorizing =
                            state.isAuthorizing &&
                            state.activeAction == AuthFlowAction.signIn;
                        final isSignUpLoading =
                            state.isAuthorizing &&
                            state.activeAction == AuthFlowAction.signUp;

                        return CustomScrollView(
                          slivers: [
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: dimens.dim30,
                                  vertical: dimens.dim24,
                                ),
                                child: Column(
                                  children: [
                                    Align(
                                      alignment: AlignmentDirectional.centerEnd,
                                      child: Entrance(
                                        offset: const Offset(0, -0.4),
                                        child: GuestChip(
                                          onTap: state.isAuthorizing
                                              ? null
                                              : authCubit.continueAsGuest,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Entrance(
                                      delay: _step * 2,
                                      child: const BrandLogo(),
                                    ),
                                    SizedBox(height: dimens.dim23),
                                    Entrance(
                                      delay: _step * 3,
                                      child: const WelcomeSubtitle(),
                                    ),
                                    if (state.status ==
                                        AuthStatus.sessionValidationError) ...[
                                      SizedBox(height: dimens.dim20),
                                      _SessionValidationRetryCard(
                                        message: state.errorMessage != null
                                            ? localizeMessage(
                                                state.errorMessage!,
                                                locale,
                                              )
                                            : locale.unknownError,
                                        onRetry: authCubit.retryLastAction,
                                      ),
                                    ],
                                    if (state.showSignUpReturnPrompt) ...[
                                      SizedBox(height: dimens.dim20),
                                      _SignUpReturnPromptCard(
                                        onDismiss:
                                            authCubit.dismissSignUpPrompt,
                                      ),
                                    ],
                                    SizedBox(height: dimens.dim26),
                                    Entrance(
                                      delay: _step * 4,
                                      child: AuthButton(
                                        label: locale.signIn,
                                        background: colors.shirazApprox,
                                        foreground: colorScheme.onPrimary,
                                        isLoading: isSignInAuthorizing,
                                        onPressed: state.isAuthorizing
                                            ? null
                                            : authCubit.signInWithTmdb,
                                      ),
                                    ),
                                    SizedBox(height: dimens.dim20),
                                    Entrance(
                                      delay: _step * 5,
                                      child: AuthButton(
                                        label: locale.signUp,
                                        background: colors.porcelainApprox,
                                        foreground: colors.governorBayApprox,
                                        isLoading: isSignUpLoading,
                                        onPressed: state.isAuthorizing
                                            ? null
                                            : authCubit.signUpWithTmdb,
                                      ),
                                    ),
                                    if (isSignInAuthorizing) ...[
                                      SizedBox(height: dimens.dim12),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          if (state.isAwaitingApproval)
                                            Flexible(
                                              child: Text(
                                                locale
                                                    .authWaitingForTmdbApproval,
                                                style: typography.xSmallMedium
                                                    .copyWith(
                                                      color: colors.mutedText,
                                                    ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          TextButton(
                                            onPressed:
                                                authCubit.cancelAuthorization,
                                            child: Text(
                                              locale.cancel,
                                              style: typography.xSmallSemiBold
                                                  .copyWith(
                                                    color: colors
                                                        .governorBayApprox,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                    SizedBox(height: dimens.dim26),
                                    Entrance(
                                      delay: _step * 6,
                                      offset: Offset.zero,
                                      child: Divider(
                                        color: colors.mysticApprox,
                                        thickness: 1,
                                        height: 1,
                                      ),
                                    ),
                                    SizedBox(height: dimens.dim30),
                                    Entrance(
                                      delay: _step * 7,
                                      child: AuthButton(
                                        label: locale.facebookSignIn,
                                        icon: Icons.facebook,
                                        background: colors.chambrayApprox,
                                        foreground: colorScheme.onPrimary,
                                        onPressed: state.isAuthorizing
                                            ? null
                                            : () => context.showSnack(
                                                locale.facebookSignInComingSoon,
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SessionValidationRetryCard extends StatelessWidget {
  const _SessionValidationRetryCard({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final locale = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(dimens.dim14),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(dimens.dim16),
        border: Border.all(color: colors.outlineVariant, width: dimens.dim1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.wifi_off_rounded,
            size: dimens.dim20,
            color: colors.crimsonApprox,
          ),
          SizedBox(width: dimens.dim10),
          Expanded(
            child: Text(
              message,
              style: typography.xSmallRegular.copyWith(
                color: colors.mirageApprox,
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(locale.retry)),
        ],
      ),
    );
  }
}

class _SignUpReturnPromptCard extends StatelessWidget {
  const _SignUpReturnPromptCard({required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final locale = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(dimens.dim14),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(dimens.dim16),
        border: Border.all(color: colors.outlineVariant, width: dimens.dim1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: dimens.dim20,
            color: colors.governorBayApprox,
          ),
          SizedBox(width: dimens.dim10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  locale.authSignUpPromptTitle,
                  style: typography.smallSemiBold.copyWith(
                    color: colors.mirageApprox,
                  ),
                ),
                SizedBox(height: dimens.dim4),
                Text(
                  locale.authSignUpPromptBody,
                  style: typography.xSmallRegular.copyWith(
                    color: colors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            tooltip: locale.dismiss,
            icon: Icon(
              Icons.close_rounded,
              size: dimens.dim18,
              color: colors.mutedText,
            ),
            constraints: const BoxConstraints(),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}
