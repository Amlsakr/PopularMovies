import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/formatters/string_helpers.dart';
import 'package:popular_movies/core/widgets/app_status_view.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class AppErrorView extends StatelessWidget {
  const AppErrorView({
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
    final local = AppLocalizations.of(context)!;
    final rawMessage = nonEmptyOrNull(errorMessage);
    return AppStatusView(
      icon: Icons.error_outline_rounded,
      iconColor: context.colors.crimsonApprox,
      message: rawMessage != null
          ? localizeMessage(rawMessage, local)
          : defaultErrorMessage,
      actionLabel: onRetry != null ? local.retry : null,
      onAction: onRetry,
    );
  }
}
