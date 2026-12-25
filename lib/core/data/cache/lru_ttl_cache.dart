import 'dart:collection';

class LruTtlCacheEntry<V> {
  const LruTtlCacheEntry({required this.value, required this.cachedAt});

  final V value;
  final DateTime cachedAt;
}

class LruTtlCache<K, V> {
  LruTtlCache({required this.maxEntries, required this.ttl});

  final int maxEntries;
  final Duration ttl;

  final LinkedHashMap<K, LruTtlCacheEntry<V>> _entries =
      LinkedHashMap<K, LruTtlCacheEntry<V>>();

  int get length => _entries.length;

  LruTtlCacheEntry<V>? getEntry(K key) => _entries[key];

  bool isFresh(DateTime? cachedAt, DateTime now) {
    if (cachedAt == null) return false;
    final age = now.difference(cachedAt);
    return !age.isNegative && age <= ttl;
  }

  void put(K key, V value, DateTime cachedAt) {
    _entries.remove(key);
    _entries[key] = LruTtlCacheEntry<V>(value: value, cachedAt: cachedAt);
    while (_entries.length > maxEntries) {
      _entries.remove(_entries.keys.first);
    }
  }
}
