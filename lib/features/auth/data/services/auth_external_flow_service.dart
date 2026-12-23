import 'package:app_links/app_links.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/network/api_constants.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/web_url_helper.dart';

import '../../domain/services/auth_external_flow_service.dart';

export '../../domain/services/auth_external_flow_service.dart';

@LazySingleton(as: AuthDeepLinkService)
class AppLinksAuthDeepLinkService implements AuthDeepLinkService {
  AppLinks? _client;

  AppLinks get _appLinks => _client ??= AppLinks();

  @override
  Future<Uri?> getInitialLink() => _appLinks.getInitialLink();

  @override
  Stream<Uri> get uriLinkStream => _appLinks.uriLinkStream;

  @override
  AuthCallbackResult parseCallbackUri(Uri uri) {
    final normalizedPath = uri.path.endsWith('/') && uri.path.length > 1
        ? uri.path.substring(0, uri.path.length - 1)
        : uri.path;
    final matchesCallback =
        uri.scheme.toLowerCase() == AppConstants.authCallbackScheme &&
        uri.host.toLowerCase() == AppConstants.authCallbackHost &&
        normalizedPath == AppConstants.authCallbackPath;

    if (!matchesCallback) {
      return const AuthCallbackIgnored();
    }

    final requestToken = uri.queryParameters['request_token']?.trim() ?? '';
    final approved = uri.queryParameters['approved'] == 'true';
    final denied = uri.queryParameters['denied'] == 'true';

    if (denied || !approved || requestToken.isEmpty) {
      return const AuthCallbackCancelled();
    }

    return AuthCallbackApproved(requestToken);
  }
}

@LazySingleton(as: AuthUrlLauncher)
class UrlLauncherAuthUrlLauncher implements AuthUrlLauncher {
  @override
  Uri buildAuthenticateUri(String requestToken) =>
      ApiConstants.tmdbAuthenticateUri(
        requestToken,
        AppConstants.authCallbackUrl,
      );

  @override
  Uri get signUpUri => Uri.parse(ApiConstants.tmdbSignUpUrl);

  @override
  Future<bool> launchExternalUri(Uri uri) =>
      WebUrlHelper.launchExternalUri(uri);
}
