import 'package:flutter/material.dart';

extension SnackBarContextExtension on BuildContext {
  void showSnack(
    String message, {
    SnackBarAction? action,
    SnackBarBehavior? behavior,
    Duration? duration,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(this);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: action,
          behavior: behavior,
          duration: duration ?? const Duration(milliseconds: 4000),
          persist: false,
        ),
      );
  }
}
