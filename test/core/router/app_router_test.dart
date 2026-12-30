import 'package:flutter_test/flutter_test.dart';
import 'package:popular_movies/core/router/app_router.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';

void main() {
  group('routeBucketForStatus', () {
    test('maps every AuthStatus to the expected route bucket', () {
      expect(routeBucketForStatus(AuthStatus.initial), AuthRouteBucket.splash);
      expect(
        routeBucketForStatus(AuthStatus.unauthenticated),
        AuthRouteBucket.welcome,
      );
      expect(
        routeBucketForStatus(AuthStatus.authorizing),
        AuthRouteBucket.welcome,
      );
      expect(
        routeBucketForStatus(AuthStatus.sessionValidationError),
        AuthRouteBucket.welcome,
      );
      expect(
        routeBucketForStatus(AuthStatus.authenticated),
        AuthRouteBucket.app,
      );
      expect(routeBucketForStatus(AuthStatus.guest), AuthRouteBucket.app);
    });
  });
}
