import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../utils/constants/app_constants.dart';

@LazySingleton()
class SecureStorage {
  final FlutterSecureStorage _storage;
  Future<void> _pendingTokenOpChain = Future<void>.value();

  SecureStorage(this._storage);

  Future<String?> _safeRead(String key) async {
    try {
      return await _storage.read(key: key);
    } on PlatformException {
      await _safeDelete(key);
      return null;
    }
  }

  Future<void> _safeWrite(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } on PlatformException {
      await _safeDelete(key);
      await _storage.write(key: key, value: value);
    }
  }

  Future<void> _safeDelete(String key) async {
    try {
      await _storage.delete(key: key);
    } on PlatformException {
      // Ignore keystore corruption during deletion so cleanup cannot deadlock.
    }
  }

  Future<T> _serializePendingTokenOp<T>(Future<T> Function() action) {
    final completer = _pendingTokenOpChain.then(
      (_) => action(),
      onError: (_) => action(),
    );
    _pendingTokenOpChain = completer.then<void>((_) {}, onError: (_) {});
    return completer;
  }

  Future<String?> readAccessToken() => _safeRead(AppConstants.accessTokenKey);
  Future<void> saveAccessToken(String token) =>
      _safeWrite(AppConstants.accessTokenKey, token);
  Future<void> clearAccessToken() => _safeDelete(AppConstants.accessTokenKey);

  Future<String?> readSessionId() => _safeRead(AppConstants.tmdbSessionIdKey);
  Future<void> saveSessionId(String sessionId) =>
      _safeWrite(AppConstants.tmdbSessionIdKey, sessionId);
  Future<void> clearSessionId() async {
    const key = AppConstants.tmdbSessionIdKey;
    await _storage.delete(key: key);
    if (await _storage.read(key: key) != null) {
      throw StateError('Session removal failed');
    }
  }

  Future<void> savePendingRequestToken({
    required String token,
    required String expiresAt,
  }) {
    return _serializePendingTokenOp(() async {
      await _safeWrite(AppConstants.pendingRequestTokenKey, token);
      await _safeWrite(AppConstants.pendingRequestTokenExpiresAtKey, expiresAt);
    });
  }

  Future<({String token, String expiresAt})?> readPendingRequestToken() {
    return _serializePendingTokenOp(() async {
      final token = await _safeRead(AppConstants.pendingRequestTokenKey);
      if (token == null || token.isEmpty) return null;
      final expiresAt =
          await _safeRead(AppConstants.pendingRequestTokenExpiresAtKey) ?? '';
      return (token: token, expiresAt: expiresAt);
    });
  }

  Future<void> clearPendingRequestToken() {
    return _serializePendingTokenOp(() async {
      await _storage.delete(key: AppConstants.pendingRequestTokenKey);
      await _storage.delete(key: AppConstants.pendingRequestTokenExpiresAtKey);
    });
  }
}
