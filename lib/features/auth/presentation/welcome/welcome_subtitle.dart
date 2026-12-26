import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class WelcomeSubtitle extends StatelessWidget {
  const WelcomeSubtitle({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Text(
      AppLocalizations.of(context)!.byCreatingAccount,
      textAlign: TextAlign.center,
      style: context.typography.mediumSemiBold.copyWith(
        height: 1.5,
        color: colors.mutedText,
      ),
    );
  }
}
