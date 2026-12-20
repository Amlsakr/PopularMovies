import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/features/auth/domain/repository/auth_repository.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
  guest,
}

@injectable
class AuthCubit extends Cubit<AuthStatus> {
  final AuthRepository _authRepository;
  static const _minSplashDuration = Duration(milliseconds: 1200);
  AuthCubit(this._authRepository) : super(AuthStatus.initial);

  Future<void> checkAuth() async {
    // Run the check and a minimum splash time together, so there is no flicker
    final results = await Future.wait([
      _authRepository.isLoggedIn(),
      Future.delayed(_minSplashDuration),
    ]);
    emit(
      results.first as bool
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated,
    );
  }

  Future<String?> login(String email, String password) async {
    final result = await _authRepository.login(email, password);
    switch (result) {
      case Success<void>():
        emit(AuthStatus.authenticated);
        return null;
      case ResultError<void>():
        return result.failure.message;
    }
  }

  // Future<String?> register(String name, String email, String password) async {
  //   final result = await _authRepository.register(name, email, password);
  //   return _handle(result);
  // }

  /// Guest mode is in-memory only, so a restart returns to the welcome screen.
  void continueAsGuest() => _emitSafe(AuthStatus.guest);

  Future<void> logout() async {
    await _authRepository.logout(); // clears the token (no-op for guests)
    _emitSafe(AuthStatus.unauthenticated);
  }

  // Prevents "emit after close" errors if the cubit is disposed mid-request.
  void _emitSafe(AuthStatus status) {
    if (!isClosed) emit(status);
  }
}
