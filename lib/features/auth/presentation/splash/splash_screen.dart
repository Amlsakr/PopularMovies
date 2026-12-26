import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:popular_movies/core/utils/constants/app_assets.dart';
import 'package:popular_movies/core/widgets/app_annotated_region.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import '../../../../core/theme/theme_extensions.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scaffoldBg = theme.scaffoldBackgroundColor;
    final locale = AppLocalizations.of(context)!;

    return AppAnnotatedRegion(
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            final scale = (constraints.maxWidth / dimens.designWidth)
                .clamp(0.85, 1.2)
                .toDouble();
            final topOffset =
                constraints.maxHeight * (dimens.dim92 / dimens.designHeight);
            final bgImage = Image.asset(
              AppAssets.splashBackground,
              fit: BoxFit.cover,
              alignment: AlignmentDirectional.centerEnd,
              excludeFromSemantics: true,
            );
            final logoImage = Image.asset(
              isDark ? AppAssets.logoDark : AppAssets.logoLight,
              fit: BoxFit.contain,
              semanticLabel: locale.appLogo,
            );

            return Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.hardEdge,
              children: [
                PositionedDirectional(
                  top: topOffset,
                  start: 0,
                  end: 0,
                  bottom: -topOffset,
                  child: reduceMotion
                      ? bgImage
                      : bgImage.animate().fadeIn(
                          duration: 600.ms,
                          curve: Curves.easeOut,
                        ),
                ),
                if (isDark)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.0, 0.22, 0.55, 1.0],
                            colors: [
                              scaffoldBg,
                              scaffoldBg.withValues(alpha: 0.72),
                              scaffoldBg.withValues(alpha: 0.58),
                              scaffoldBg.withValues(alpha: 0.92),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                Center(
                  child: SizedBox(
                    width: 249.72 * scale,
                    height: 44.07 * scale,
                    child: reduceMotion
                        ? logoImage
                        : logoImage
                              .animate()
                              .fadeIn(duration: 500.ms, curve: Curves.easeOut)
                              .scale(
                                begin: const Offset(0.5, 0.5),
                                duration: 700.ms,
                                curve: Curves.easeOutBack,
                              )
                              .moveY(
                                begin: 35 * scale,
                                end: 0,
                                duration: 700.ms,
                                curve: Curves.easeOutCubic,
                              ),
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
