import 'package:flutter_bloc/flutter_bloc.dart';

int normalizePage(int page) => page < 1 ? 1 : page;

/// Appends items from [incoming] whose IDs are not already in [existing],
/// returning an unmodifiable list preserving order.
List<T> mergeUniqueById<T>(
  List<T> existing,
  List<T> incoming,
  int Function(T item) idOf,
) {
  final existingIds = existing.map(idOf).toSet();
  return List<T>.unmodifiable(<T>[
    ...existing,
    ...incoming.where((item) => !existingIds.contains(idOf(item))),
  ]);
}

/// Returns an unmodifiable copy of [current] with [id] added or removed.
Set<int> toggleIdInSet(Set<int> current, int id, {required bool add}) {
  final updated = Set<int>.from(current);
  if (add) {
    updated.add(id);
  } else {
    updated.remove(id);
  }
  return Set<int>.unmodifiable(updated);
}

/// Serializes matching BLoC events sequentially without an extra dependency.
EventTransformer<Event> sequentialEventTransformer<Event>() =>
    (events, mapper) => events.asyncExpand(mapper);
