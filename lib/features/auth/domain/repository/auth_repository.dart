import '../../../../core/utils/result.dart';

abstract class AuthRepository {
  Future<bool> isLoggedIn();
  Future<Result<void>> login(String email, String password);
  Future<void> logout();
}
