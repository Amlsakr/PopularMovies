import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Triggers [trigger] and completes when [bloc] emits a state matching [isDone]
/// or closes, preventing dangling futures when navigating away mid-refresh.
Future<void> waitForBlocRefresh<S>(
  StateStreamable<S> bloc, {
  required bool Function(S state) isDone,
  required VoidCallback trigger,
  bool Function(S state)? isInProgress,
}) async {
  if (bloc is BlocBase<S> && bloc.isClosed) return;

  final completer = Completer<void>();
  var sawInProgress = isInProgress == null || isInProgress(bloc.state);
  final subscription = bloc.stream.listen(
    (state) {
      if (isInProgress != null && isInProgress(state)) {
        sawInProgress = true;
      }
      if (!completer.isCompleted && sawInProgress && isDone(state)) {
        completer.complete();
      }
    },
    onDone: () {
      if (!completer.isCompleted) {
        completer.complete();
      }
    },
    onError: (_, _) {
      if (!completer.isCompleted) {
        completer.complete();
      }
    },
  );

  try {
    trigger();
    await completer.future;
  } finally {
    await subscription.cancel();
  }
}
