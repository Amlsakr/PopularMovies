import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/features/auth/presentation/welcome/welcome_subtitle.dart';

import '../../../../core/widgets/auth_button.dart';
import '../../../../core/widgets/entrance.dart';
import '../cubit/auth_cubit.dart';
import 'brand_logo.dart';
import 'guest_chip.dart';
import 'header_image.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const Duration _step = Duration(milliseconds: 90);
  static const double _headerRatio = 402 / 812;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                HeaderImage(height: constraints.maxHeight * _headerRatio),
                SafeArea(
                  child: CustomScrollView(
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
                                    onTap: () => context
                                        .read<AuthCubit>()
                                        .continueAsGuest(),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Entrance(delay: _step * 2, child: BrandLogo()),
                              SizedBox(height: dimens.dim23),
                              Entrance(
                                delay: _step * 3,
                                child: const WelcomeSubtitle(),
                              ),
                              SizedBox(height: dimens.dim26),
                              Entrance(
                                delay: _step * 4,
                                child: AuthButton(
                                  label: AppString.signIn,
                                  background: colors.shirazApprox,
                                  foreground: colorScheme.onPrimary,
                                  onPressed: () => context.push('/login'),
                                ),
                              ),
                              SizedBox(height: dimens.dim20),
                              Entrance(
                                delay: _step * 5,
                                child: AuthButton(
                                  label: AppString.signUp,
                                  background: colors.porcelainApprox,
                                  foreground: colors.governorBayApprox,
                                  onPressed: () => context.push('/register'),
                                ),
                              ),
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
                                  onPressed: () => ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            AppString.facebookSignInComingSoon,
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
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
