import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';

class HorizontalMediaStateView extends StatelessWidget {
  const HorizontalMediaStateView({
    super.key,
    required this.message,
    this.onRetry,
    this.errorLayout = Axis.horizontal,
    this.padding,
  });

  final String message;
  final VoidCallback? onRetry;
  final Axis errorLayout;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final typography = context.typography;
    final colors = context.colors;
    final retry = onRetry;

    final content = <Widget>[
      Text(
        message,
        textAlign: errorLayout == Axis.vertical ? TextAlign.center : null,
        style: typography.smallRegular.copyWith(color: colors.outline),
      ),
      if (retry != null) ...[
        SizedBox(
          width: errorLayout == Axis.horizontal ? context.dimens.dim8 : null,
          height: errorLayout == Axis.vertical ? context.dimens.dim12 : null,
        ),
        TextButton(onPressed: retry, child: const Text(AppString.retry)),
      ],
    ];

    return Center(
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: errorLayout == Axis.vertical
            ? Column(mainAxisSize: MainAxisSize.min, children: content)
            : Row(mainAxisSize: MainAxisSize.min, children: content),
      ),
    );
  }
}
