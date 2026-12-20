import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/string/app_string.dart';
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            final scale = (constraints.maxWidth / dimens.designWidth)
                .clamp(0.85, 1.2)
                .toDouble();
            final topOffset =
                constraints.maxHeight * (dimens.dim92 / dimens.designHeight);
            final bgImage = Image.asset(
              'assets/images/splash_bg.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              excludeFromSemantics: true,
            );
            final logoImage = Image.asset(
              isDark ? 'assets/images/logo_dark.png' : 'assets/images/logo.png',
              fit: BoxFit.contain,
              semanticLabel: AppString.appLogo,
            );

            return Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  top: topOffset,
                  left: 0,
                  right: 0,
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
