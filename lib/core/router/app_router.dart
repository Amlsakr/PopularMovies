import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:popular_movies/core/di/injection_container.dart';
import 'package:popular_movies/core/router/app_routes.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:popular_movies/features/auth/presentation/welcome/welcome_screen.dart';
import 'package:popular_movies/features/auth/presentation/splash/splash_screen.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_bloc.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_event.dart';
import 'package:popular_movies/features/home/presentation/home_screen.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _sub;
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter(AuthCubit authCubit) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: GoRouterRefreshStream(authCubit.stream),
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final isSplash = loc == AppRoutes.splash;
      final isWelcome = loc == AppRoutes.welcome;

      switch (authCubit.state) {
        case AuthStatus.initial:
        case AuthStatus.loading:
          return isSplash ? null : AppRoutes.splash;
        case AuthStatus.authenticated:
        case AuthStatus.guest:
          return (isSplash || isWelcome) ? AppRoutes.home : null;
        case AuthStatus.unauthenticated:
          return AppRoutes.home;
        case AuthStatus.error:
          return isSplash ? AppRoutes.welcome : null;
      }
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        name: AppRoutes.welcome,
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const WelcomeScreen(),
          transitionDuration: const Duration(milliseconds: 500),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: AppRoutes.home,
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: BlocProvider(
            create: (_) => getIt<HomeBloc>()..add(const HomeStarted()),
            child: const HomeScreen(),
          ),
          transitionDuration: const Duration(milliseconds: 500),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        body: Center(child: Text('Page not found: ${state.error}')),
      );
    },
  );
}
