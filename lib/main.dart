import 'dart:async';

import 'package:flutter/material.dart';
import 'package:popular_movies/app/app.dart';
import 'package:popular_movies/core/di/injection_container.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:popular_movies/features/home/domain/repositories/home_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  unawaited(sl<HomeRepository>().getMovieGenres());
  final auth = sl<AuthCubit>()..checkAuth();
  runApp(PrandanaApp(authCubit: auth, closeAuthCubitOnDispose: false));
}
