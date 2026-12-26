import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:popular_movies/core/utils/constants/app_assets.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import '../../../../core/theme/theme_extensions.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final locale = AppLocalizations.of(context)!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          AppAssets.filmReelIcon,
          colorFilter: ColorFilter.mode(
            context.colors.mirageApprox,
            BlendMode.srcIn,
          ),
          width: dimens.dim24,
          height: dimens.dim24,
        ),
        SizedBox(width: dimens.dim8),
        Text.rich(
          TextSpan(
            style: context.typography.largeSemiBold.copyWith(
              color: context.colors.mirageApprox,
            ),
            children: [
              TextSpan(text: locale.pr),
              TextSpan(
                text: locale.a,
                style: context.typography.largeSemiBold.copyWith(
                  color: context.colors.governorBayApprox,
                ),
              ),
              TextSpan(text: locale.ndana),
            ],
          ),
        ),
      ],
    );
  }
}
