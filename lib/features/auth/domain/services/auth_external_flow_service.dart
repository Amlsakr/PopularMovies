import 'package:equatable/equatable.dart';

sealed class AuthCallbackResult extends Equatable {
  const AuthCallbackResult();

  @override
  List<Object?> get props => const [];
}

class AuthCallbackIgnored extends AuthCallbackResult {
  const AuthCallbackIgnored();
}

class AuthCallbackCancelled extends AuthCallbackResult {
  const AuthCallbackCancelled();
}

class AuthCallbackApproved extends AuthCallbackResult {
  const AuthCallbackApproved(this.requestToken);

  final String requestToken;

  @override
  List<Object?> get props => [requestToken];
}

abstract interface class AuthDeepLinkService {
  Future<Uri?> getInitialLink();

  Stream<Uri> get uriLinkStream;

  AuthCallbackResult parseCallbackUri(Uri uri);
}

abstract interface class AuthUrlLauncher {
  Uri buildAuthenticateUri(String requestToken);

  Uri get signUpUri;

  Future<bool> launchExternalUri(Uri uri);
}
