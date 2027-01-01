import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:popular_movies/app/locale_cubit.dart';
import 'package:popular_movies/app/theme_cubit.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/utils/constants/app_assets.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/core/utils/extensions/snackbar_extension.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_state.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

import '../core/di/injection_container.dart';
import '../core/router/app_router.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';

class PrandanaApp extends StatefulWidget {
  const PrandanaApp({
    super.key,
    required this.authCubit,
    this.closeAuthCubitOnDispose = true,
    this.watchlistCubit,
    this.themeCubit,
    this.localeCubit,
  });

  final AuthCubit authCubit;
  final bool closeAuthCubitOnDispose;
  final WatchlistCubit? watchlistCubit;
  final ThemeCubit? themeCubit;
  final LocaleCubit? localeCubit;

  @override
  State<PrandanaApp> createState() => _PrandanaAppState();
}

class _PrandanaAppState extends State<PrandanaApp> with WidgetsBindingObserver {
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();
  late GoRouterRefreshStream _routerRefresh;
  late GoRouter _router;
  bool _precached = false;
  bool? _cachedIsTablet;
  ThemeData? _cachedLightTheme;
  ThemeData? _cachedDarkTheme;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initRouter(widget.authCubit);
  }

  void _initRouter(AuthCubit cubit) {
    _routerRefresh = GoRouterRefreshStream(
      cubit.stream
          .map((state) => routeBucketForStatus(state.status))
          .distinct(),
    );
    _router = createRouter(cubit, refreshListenable: _routerRefresh);
  }

  @override
  void didUpdateWidget(covariant PrandanaApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.authCubit, widget.authCubit)) {
      _router.dispose();
      _routerRefresh.dispose();
      if (oldWidget.closeAuthCubitOnDispose) {
        unawaited(oldWidget.authCubit.close());
      }
      _initRouter(widget.authCubit);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      unawaited(
        precacheImage(const AssetImage(AppAssets.splashBackground), context),
      );
      unawaited(precacheImage(const AssetImage(AppAssets.logoLight), context));
      unawaited(precacheImage(const AssetImage(AppAssets.logoDark), context));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.authCubit.onAppResumed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    _routerRefresh.dispose();
    if (widget.closeAuthCubitOnDispose) {
      unawaited(widget.authCubit.close());
    }
    super.dispose();
  }

  void _ensureThemes(bool isTablet) {
    if (_cachedIsTablet == isTablet &&
        _cachedLightTheme != null &&
        _cachedDarkTheme != null) {
      return;
    }
    _cachedIsTablet = isTablet;
    _cachedLightTheme = AppTheme.lightTheme(isTablet: isTablet);
    _cachedDarkTheme = AppTheme.darkTheme(isTablet: isTablet);
  }

  void _showGlobalSnack(String message) =>
      showSnackOnMessenger(_scaffoldMessengerKey.currentState, message);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(value: widget.authCubit),
        if (widget.watchlistCubit != null)
          BlocProvider<WatchlistCubit>.value(value: widget.watchlistCubit!)
        else
          BlocProvider<WatchlistCubit>(
            create: (_) {
              final cubit = sl<WatchlistCubit>();
              final authState = widget.authCubit.state;
              if (authState.isAuthenticated && authState.account != null) {
                unawaited(cubit.syncAll());
              }
              return cubit;
            },
          ),
        if (widget.themeCubit != null)
          BlocProvider<ThemeCubit>.value(value: widget.themeCubit!)
        else
          BlocProvider(create: (_) => sl<ThemeCubit>()),
        if (widget.localeCubit != null)
          BlocProvider<LocaleCubit>.value(value: widget.localeCubit!)
        else
          BlocProvider(create: (_) => sl<LocaleCubit>()),
      ],
      child: Builder(
        builder: (context) {
          final themeMode = context.watch<ThemeCubit>().state;
          final locale = context.watch<LocaleCubit>().state;
          return BlocListener<AuthCubit, AuthState>(
            listenWhen: (previous, current) =>
                previous.isAuthenticated != current.isAuthenticated ||
                previous.account?.id != current.account?.id,
            listener: (context, authState) {
              final watchlistCubit = context.read<WatchlistCubit>();
              if (authState.isAuthenticated && authState.account != null) {
                unawaited(watchlistCubit.syncAll(forceRefresh: true));
              } else if (!authState.isAuthenticated) {
                watchlistCubit.clear();
              }
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isTablet =
                    constraints.maxWidth >= AppConstants.tabletBreakpoint;
                _ensureThemes(isTablet);
                return MaterialApp.router(
                  scaffoldMessengerKey: _scaffoldMessengerKey,
                  onGenerateTitle: (context) =>
                      AppLocalizations.of(context)!.appTitle,
                  routerConfig: _router,
                  theme: _cachedLightTheme,
                  darkTheme: _cachedDarkTheme,
                  themeMode: themeMode,
                  locale: locale,
                  debugShowCheckedModeBanner: false,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  builder: (context, child) => MultiBlocListener(
                    listeners: [
                      BlocListener<WatchlistCubit, WatchlistState>(
                        listenWhen: (previous, current) =>
                            previous.errorNonce != current.errorNonce &&
                            current.errorMessage != null,
                        listener: (context, state) {
                          final l10n = AppLocalizations.of(context);
                          final message = state.errorMessage;
                          if (l10n != null && message != null) {
                            _showGlobalSnack(localizeMessage(message, l10n));
                          }
                        },
                      ),
                      BlocListener<WatchlistCubit, WatchlistState>(
                        listenWhen: (previous, current) =>
                            previous.feedbackNonce != current.feedbackNonce &&
                            current.feedbackType != null,
                        listener: (context, state) {
                          final l10n = AppLocalizations.of(context);
                          final feedback = state.feedbackType;
                          if (l10n != null && feedback != null) {
                            _showGlobalSnack(
                              feedback == WatchlistFeedbackType.added
                                  ? l10n.addedToWatchlist
                                  : l10n.removedFromWatchlist,
                            );
                          }
                        },
                      ),
                    ],
                    child: child ?? const SizedBox.shrink(),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
