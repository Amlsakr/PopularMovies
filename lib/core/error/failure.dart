import '../theme/string/app_string.dart';

sealed class Failure implements Exception {
  final String message;

  const Failure(this.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = AppString.noInternetConnection]);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = AppString.serverError]);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = AppString.authFailed]);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = AppString.connectionTimedOut]);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = AppString.unknownError]);
}
