import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/formatters/string_helpers.dart';
import 'package:popular_movies/core/widgets/app_status_view.dart';

class MediaDetailsErrorView extends StatelessWidget {
  const MediaDetailsErrorView({
    super.key,
    required this.defaultErrorMessage,
    this.onRetry,
    this.errorMessage,
  });

  final String? errorMessage;
  final String defaultErrorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return AppStatusView(
      icon: Icons.error_outline_rounded,
      iconColor: context.colors.crimsonApprox,
      message: nonEmptyOrNull(errorMessage) ?? defaultErrorMessage,
      actionLabel: onRetry != null ? AppString.retry : null,
      onAction: onRetry,
    );
  }
}
