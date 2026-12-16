import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:popular_movies/core/storage/secure_storage.dart';
import 'package:popular_movies/features/auth/data/auth_repository.dart';
import 'package:popular_movies/features/auth/domain/repository/auth_repository.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';

final getIt = GetIt.instance;

void setUpDI() {
  getIt
    ..registerLazySingleton<TokenStorage>(
      () => TokenStorage(const FlutterSecureStorage()),
    )
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(getIt()))
    ..registerFactory(() => AuthCubit(getIt()));
}
