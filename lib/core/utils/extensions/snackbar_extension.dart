import 'package:flutter/material.dart';

void showSnackOnMessenger(
  ScaffoldMessengerState? messenger,
  String message, {
  SnackBarAction? action,
  SnackBarBehavior? behavior,
  Duration? duration,
}) {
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

extension SnackBarContextExtension on BuildContext {
  void showSnack(
    String message, {
    SnackBarAction? action,
    SnackBarBehavior? behavior,
    Duration? duration,
  }) => showSnackOnMessenger(
    ScaffoldMessenger.maybeOf(this),
    message,
    action: action,
    behavior: behavior,
    duration: duration,
  );
}
