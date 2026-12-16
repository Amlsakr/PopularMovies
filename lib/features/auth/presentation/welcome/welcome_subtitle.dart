import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';

import '../../../../core/theme/string/app_string.dart';

class WelcomeSubtitle extends StatelessWidget {
  const WelcomeSubtitle({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Text(
      AppString.byCreatingAccount,
      textAlign: TextAlign.center,
      style: context.typography.mediumSemiBold.copyWith(
        height: 1.5,
        color: colors.mirageApprox.withValues(alpha: 0.36),
      ),
    );
  }
}
