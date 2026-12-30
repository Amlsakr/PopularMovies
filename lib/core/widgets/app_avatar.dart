import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.size,
    this.initial,
    this.imageUrl,
    this.compact = false,
    this.backgroundColor,
    this.foregroundColor,
    this.border,
    this.iconSize,
  });

  final double size;
  final String? initial;
  final String? imageUrl;
  final bool compact;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BoxBorder? border;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    final value = initial?.trim();
    final dimens = context.dimens;
    final foreground =
        foregroundColor ?? Theme.of(context).colorScheme.onSecondary;
    final resolvedIconSize =
        iconSize ??
        (size * AppConstants.avatarFallbackIconRatio)
            .clamp(dimens.dim14, dimens.dim48)
            .toDouble();

    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor ?? context.colors.governorBayApprox,
        border: border,
      ),
      child: value == null || value.isEmpty
          ? Icon(
              Icons.person_outline_rounded,
              size: resolvedIconSize,
              color: foreground,
            )
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style:
                    (compact
                            ? context.typography.xSmallSemiBold
                            : context.typography.xxLargeBold)
                        .copyWith(color: foreground),
              ),
            ),
    );
    if (url == null || url.isEmpty) return fallback;
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, _) => fallback,
        errorWidget: (_, _, _) => fallback,
      ),
    );
  }
}
