import 'package:popular_movies/core/utils/result.dart';

import '../../../core/storage/secure_storage.dart';
import '../domain/repository/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final TokenStorage _tokens;

  AuthRepositoryImpl(this._tokens);

  @override
  Future<bool> isLoggedIn() async {
    final token = await _tokens.read();
    return token != null && token.isNotEmpty;
    // Real app: also check expiry / try a refresh token here
  }

  @override
  Future<Result<void>> login(String email, String password) async {
    try {
      // final res = await _dio.post('/login', data: {...});
      await _tokens.save('fake_token'); // replace with res.data['token']
      return const Success(null);
    } catch (_) {
      return const Error(ServerFailure('Login failed'));
    }
  }

  @override
  Future<void> logout() => _tokens.clear();
}
