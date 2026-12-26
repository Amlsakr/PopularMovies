import 'package:flutter/material.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/utils/constants/app_constants.dart';

class GuestChip extends StatelessWidget {
  const GuestChip({super.key, required this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final colorScheme = Theme.of(context).colorScheme;
    final locale = AppLocalizations.of(context)!;
    return Material(
      color: colorScheme.surface,
      elevation: AppConstants.elevation8,
      shadowColor: colors.mysticApprox,
      shape: StadiumBorder(side: BorderSide(color: colors.mysticApprox)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          width: dimens.dim125,
          height: dimens.dim45,
          child: Center(
            child: Text(
              locale.asGuest,
              style: context.typography.mediumRegular.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
