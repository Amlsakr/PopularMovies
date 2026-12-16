import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/string/app_string.dart';
import '../../../../core/theme/theme_extensions.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          'assets/icons/film_reel.svg',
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
              const TextSpan(text: 'PR'),
              TextSpan(
                text: 'A',
                style: context.typography.largeSemiBold.copyWith(
                  color: context.colors.governorBayApprox,
                ),
              ),
              const TextSpan(text: 'NDANA'),
            ],
          ),
        ),
      ],
    );
  }
}
