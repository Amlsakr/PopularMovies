import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:popular_movies/core/di/injection_container.dart';
import 'package:popular_movies/core/router/app_routes.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:popular_movies/features/auth/presentation/splash/splash_screen.dart';
import 'package:popular_movies/features/auth/presentation/welcome/welcome_screen.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_event.dart';
import 'package:popular_movies/features/favorites/presentation/favorites_screen.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_bloc.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_event.dart';
import 'package:popular_movies/features/home/presentation/home_screen.dart';
import 'package:popular_movies/features/movie_details/presentation/bloc/movie_details_bloc.dart';
import 'package:popular_movies/features/movie_details/presentation/bloc/movie_details_event.dart';
import 'package:popular_movies/features/movie_details/presentation/movie_details_screen.dart';
import 'package:popular_movies/features/search/presentation/bloc/search_bloc.dart';
import 'package:popular_movies/features/search/presentation/bloc/search_event.dart';
import 'package:popular_movies/features/search/presentation/search_screen.dart';
import 'package:popular_movies/features/tv_show_details/presentation/bloc/tv_show_details_bloc.dart';
import 'package:popular_movies/features/tv_show_details/presentation/bloc/tv_show_details_event.dart';
import 'package:popular_movies/features/tv_show_details/presentation/tv_show_details_screen.dart';
import 'package:popular_movies/features/tv_shows/presentation/bloc/tv_shows_bloc.dart';
import 'package:popular_movies/features/tv_shows/presentation/bloc/tv_shows_event.dart';
import 'package:popular_movies/features/tv_shows/presentation/tv_shows_screen.dart';
import 'package:popular_movies/features/watchlist/presentation/watchlist_screen.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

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

enum AuthRouteBucket { splash, welcome, app }

AuthRouteBucket routeBucketForStatus(AuthStatus status) {
  switch (status) {
    case AuthStatus.initial:
      return AuthRouteBucket.splash;
    case AuthStatus.unauthenticated:
    case AuthStatus.authorizing:
    case AuthStatus.sessionValidationError:
      return AuthRouteBucket.welcome;
    case AuthStatus.authenticated:
    case AuthStatus.guest:
      return AuthRouteBucket.app;
  }
}

GoRouter createRouter(AuthCubit authCubit, {Listenable? refreshListenable}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable:
        refreshListenable ??
        GoRouterRefreshStream(
          authCubit.stream
              .map((s) => routeBucketForStatus(s.status))
              .distinct(),
        ),
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final isSplash = loc == AppRoutes.splash;
      final isWelcome = loc == AppRoutes.welcome;

      switch (authCubit.state.status) {
        case AuthStatus.initial:
          return isSplash ? null : AppRoutes.splash;
        case AuthStatus.unauthenticated:
        case AuthStatus.authorizing:
        case AuthStatus.sessionValidationError:
          return isWelcome ? null : AppRoutes.welcome;
        case AuthStatus.authenticated:
        case AuthStatus.guest:
          return (isSplash || isWelcome) ? AppRoutes.home : null;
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
          child: MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => getIt<HomeBloc>()..add(const HomeStarted()),
              ),
              BlocProvider(
                create: (_) =>
                    getIt<FavoritesBloc>()..add(const FavoritesStarted()),
              ),
            ],
            child: const HomeScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.favorites,
        name: AppRoutes.favorites,
        pageBuilder: (context, state) => _buildFadePage(
          context: context,
          state: state,
          child: BlocProvider(
            create: (_) =>
                getIt<FavoritesBloc>()..add(const FavoritesStarted()),
            child: const FavoritesScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.watchlist,
        name: AppRoutes.watchlist,
        pageBuilder: (context, state) => _buildFadePage(
          context: context,
          state: state,
          child: const WatchlistScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.search,
        name: AppRoutes.search,
        pageBuilder: (context, state) => _buildFadePage(
          context: context,
          state: state,
          child: BlocProvider(
            create: (_) => getIt<SearchBloc>()..add(const SearchStarted()),
            child: const SearchScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.tvShows,
        name: AppRoutes.tvShows,
        pageBuilder: (context, state) => _buildFadePage(
          context: context,
          state: state,
          child: BlocProvider(
            create: (_) => getIt<TvShowsBloc>()..add(const TvShowsStarted()),
            child: const TvShowsScreen(),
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
        body: Center(
          child: Text(
            AppLocalizations.of(context)?.pageNotFound ??
                AppString.pageNotFound,
          ),
        ),
      );
    },
  );
}
