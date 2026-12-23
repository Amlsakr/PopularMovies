import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:popular_movies/core/di/injection_container.dart';
import 'package:popular_movies/core/router/app_routes.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:popular_movies/features/auth/presentation/splash/splash_screen.dart';
import 'package:popular_movies/features/auth/presentation/welcome/welcome_screen.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_bloc.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_event.dart';
import 'package:popular_movies/features/home/presentation/home_screen.dart';
import 'package:popular_movies/features/movie_details/presentation/bloc/movie_details_bloc.dart';
import 'package:popular_movies/features/movie_details/presentation/bloc/movie_details_event.dart';
import 'package:popular_movies/features/movie_details/presentation/movie_details_screen.dart';
import 'package:popular_movies/features/tv_show_details/presentation/bloc/tv_show_details_bloc.dart';
import 'package:popular_movies/features/tv_show_details/presentation/bloc/tv_show_details_event.dart';
import 'package:popular_movies/features/tv_show_details/presentation/tv_show_details_screen.dart';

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

CustomTransitionPage<void> _buildFadePage({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: reduceMotion
        ? Duration.zero
        : AppConstants.routeTransitionDuration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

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
        case AuthStatus.unauthenticated:
          return (isSplash || isWelcome) ? AppRoutes.home : null;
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
        pageBuilder: (context, state) => _buildFadePage(
          context: context,
          state: state,
          child: const WelcomeScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: AppRoutes.home,
        pageBuilder: (context, state) => _buildFadePage(
          context: context,
          state: state,
          child: BlocProvider(
            create: (_) => getIt<HomeBloc>()..add(const HomeStarted()),
            child: const HomeScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.movieDetails,
        name: AppRoutes.movieDetails,
        pageBuilder: (context, state) {
          final rawId = state.pathParameters['movieId'] ?? '';
          final movieId = int.tryParse(rawId) ?? 0;
          return _buildFadePage(
            context: context,
            state: state,
            child: BlocProvider(
              create: (_) =>
                  getIt<MovieDetailsBloc>()..add(MovieDetailsStarted(movieId)),
              child: const MovieDetailsScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.tvShowDetails,
        name: AppRoutes.tvShowDetails,
        pageBuilder: (context, state) {
          final rawId = state.pathParameters['tvId'] ?? '';
          final tvId = int.tryParse(rawId) ?? 0;
          return _buildFadePage(
            context: context,
            state: state,
            child: BlocProvider(
              create: (_) =>
                  getIt<TvShowDetailsBloc>()..add(TvShowDetailsStarted(tvId)),
              child: const TvShowDetailsScreen(),
            ),
          );
        },
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        body: Center(child: Text('Page not found: ${state.error}')),
      );
    },
  );
}
