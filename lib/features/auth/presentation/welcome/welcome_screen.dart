import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/widgets/auth_button.dart';
import 'package:popular_movies/core/widgets/entrance.dart';
import 'package:popular_movies/features/auth/presentation/welcome/welcome_subtitle.dart';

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
  static const Duration _step = Duration(milliseconds: 90);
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
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: AppString.retry,
            onPressed: authCubit.retryLastAction,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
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
                                padding: EdgeInsets.fromLTRB(
                                  dimens.dim30,
                                  dimens.dim24,
                                  dimens.dim30,
                                  dimens.dim24,
                                ),
                                child: Column(
                                  children: [
                                    Align(
                                      alignment: Alignment.centerRight,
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
                                      child: BrandLogo(),
                                    ),
                                    SizedBox(height: dimens.dim23),
                                    Entrance(
                                      delay: _step * 3,
                                      child: const WelcomeSubtitle(),
                                    ),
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
                                        label: AppString.signIn,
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
                                        label: AppString.signUp,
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
                                                AppString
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
                                              AppString.cancel,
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
                                        label: AppString.facebookSignIn,
                                        icon: Icons.facebook,
                                        background: colors.chambrayApprox,
                                        foreground: colorScheme.onPrimary,
                                        onPressed: state.isAuthorizing
                                            ? null
                                            : () =>
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        AppString
                                                            .facebookSignInComingSoon,
                                                      ),
                                                    ),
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

class _SignUpReturnPromptCard extends StatelessWidget {
  const _SignUpReturnPromptCard({required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;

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
                  AppString.authSignUpPromptTitle,
                  style: typography.smallSemiBold.copyWith(
                    color: colors.mirageApprox,
                  ),
                ),
                SizedBox(height: dimens.dim4),
                Text(
                  AppString.authSignUpPromptBody,
                  style: typography.xSmallRegular.copyWith(
                    color: colors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            tooltip: AppString.dismiss,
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
