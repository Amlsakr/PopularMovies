import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../utils/constants/app_constants.dart';

@LazySingleton()
class SecureStorage {
  final FlutterSecureStorage _storage;
  SecureStorage(this._storage);

  Future<String?> readAccessToken() =>
      _storage.read(key: AppConstants.accessTokenKey);
  Future<void> saveAccessToken(String token) =>
      _storage.write(key: AppConstants.accessTokenKey, value: token);
  Future<void> clearAccessToken() =>
      _storage.delete(key: AppConstants.accessTokenKey);
}
