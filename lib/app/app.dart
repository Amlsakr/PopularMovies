import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:popular_movies/app/theme_cubit.dart';

import '../core/di/injection_container.dart';
import '../core/router/app_router.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';

class PrandanaApp extends StatefulWidget {
  const PrandanaApp({
    super.key,
    required this.authCubit,
    this.closeAuthCubitOnDispose = true,
  });

  final AuthCubit authCubit;
  final bool closeAuthCubitOnDispose;

  @override
  State<PrandanaApp> createState() => _PrandanaAppState();
}

class _PrandanaAppState extends State<PrandanaApp> with WidgetsBindingObserver {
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
      cubit.stream.map((state) => routeBucketForStatus(state.status)).distinct(),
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
      precacheImage(const AssetImage('assets/images/splash_bg.png'), context);
      precacheImage(const AssetImage('assets/images/logo.png'), context);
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

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(value: widget.authCubit),
        BlocProvider(create: (_) => sl<ThemeCubit>()),
      ],
      child: Builder(
        builder: (context) {
          final themeMode = context.watch<ThemeCubit>().state;
          return LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 600;
              _ensureThemes(isTablet);
              return MaterialApp.router(
                title: 'Prandana',
                routerConfig: _router,
                theme: _cachedLightTheme,
                darkTheme: _cachedDarkTheme,
                themeMode: themeMode,
              );
            },
          );
        },
      ),
    );
  }
}
