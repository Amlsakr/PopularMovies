import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/error/result.dart';

import '../../../core/error/failure.dart';
import '../../../core/storage/secure_storage.dart';
import '../domain/repository/auth_repository.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final SecureStorage _tokens;

  AuthRepositoryImpl(this._tokens);

  @override
  Future<bool> isLoggedIn() async {
    final token = await _tokens.readAccessToken();
    return token != null && token.isNotEmpty;
    // Real app: also check expiry / try a refresh token here
  }

  @override
  Future<Result<void>> login(String email, String password) async {
    try {
      // final res = await _dio.post('/login', data: {...});
      await _tokens.saveAccessToken(
        'fake_token',
      ); // replace with res.data['token']
      return const Success(null);
    } catch (_) {
      return Result.error(ServerFailure('Login failed'));
    }
  }

  @override
  Future<void> logout() => _tokens.clearAccessToken();
}
