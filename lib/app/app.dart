import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:popular_movies/app/theme_cubit.dart';

import '../core/di/injection_container.dart';
import '../core/router/app_router.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ThemeCubit>(),
      child: Builder(
        builder: (context) {
          final themeMode = context.watch<ThemeCubit>().state;
          return LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 600;
              return MaterialApp.router(
                title: 'PRANDANA',
                routerConfig: createRouter(sl<AuthCubit>()),
                theme: AppTheme.lightTheme(isTablet: isTablet),
                darkTheme: AppTheme.darkTheme(isTablet: isTablet),
                themeMode: themeMode,
              );
            },
          );
        },
      ),
    );
  }
}

class PrandanaApp extends StatefulWidget {
  const PrandanaApp({super.key, required this.authCubit});

  final AuthCubit authCubit;

  @override
  State<PrandanaApp> createState() => _PrandanaAppState();
}

class _PrandanaAppState extends State<PrandanaApp> {
  late final GoRouter _router = createRouter(widget.authCubit);
  bool _precached = false;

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
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ThemeCubit>(),
      child: Builder(
        builder: (context) {
          final themeMode = context.watch<ThemeCubit>().state;
          return LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 600;
              return MaterialApp.router(
                title: 'Prandana',
                routerConfig: _router,
                theme: AppTheme.lightTheme(isTablet: isTablet),
                darkTheme: AppTheme.darkTheme(isTablet: isTablet),
                themeMode: themeMode,
              );
            },
          );
        },
      ),
    );
  }
}
