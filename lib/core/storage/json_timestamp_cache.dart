import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class JsonTimestampCache<T> {
  const JsonTimestampCache({
    required SharedPreferences prefs,
    required String keyPrefix,
    required String timestampSuffix,
    required T Function(Map<String, dynamic> json) fromJson,
    required Map<String, dynamic> Function(T value) toJson,
  }) : _prefs = prefs,
       _keyPrefix = keyPrefix,
       _timestampSuffix = timestampSuffix,
       _fromJson = fromJson,
       _toJson = toJson;

  final SharedPreferences _prefs;
  final String _keyPrefix;
  final String _timestampSuffix;
  final T Function(Map<String, dynamic> json) _fromJson;
  final Map<String, dynamic> Function(T value) _toJson;

  String _dataKey(int id) => '$_keyPrefix$id';

  String _timestampKey(int id) => '${_dataKey(id)}$_timestampSuffix';

  T? read(int id) {
    try {
      final raw = _prefs.getString(_dataKey(id));
      if (raw == null || raw.isEmpty) return null;

      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return _fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  DateTime? readTimestamp(int id) {
    try {
      final millis = _prefs.getInt(_timestampKey(id));
      if (millis == null || millis <= 0) return null;
      return DateTime.fromMillisecondsSinceEpoch(millis);
    } catch (_) {
      return null;
    }
  }

  Future<void> write(int id, T value, {DateTime? cachedAt}) async {
    final encoded = jsonEncode(_toJson(value));
    final timestamp = (cachedAt ?? DateTime.now()).millisecondsSinceEpoch;
    await _prefs.setString(_dataKey(id), encoded);
    await _prefs.setInt(_timestampKey(id), timestamp);
  }
}
