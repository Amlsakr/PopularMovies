import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/storage/user_scoped_data_cleaner.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:popular_movies/features/favorites/data/datasource/favorites_local_data_source.dart';
import 'package:popular_movies/features/favorites/data/models/favorite_media_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

@module
abstract class RegisterModule {
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  @lazySingleton
  UserScopedDataCleaner userScopedDataCleaner(
    FavoritesLocalDataSource favoritesLocalDataSource,
  ) => favoritesLocalDataSource;

  @preResolve
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();

  @preResolve
  Future<Box<FavoriteMediaModel>> get favoritesBox async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(FavoriteMediaModelAdapter.typeIdValue)) {
      Hive.registerAdapter(FavoriteMediaModelAdapter());
    }
    try {
      return await Hive.openBox<FavoriteMediaModel>(
        AppConstants.hiveBoxFavorites,
      );
    } catch (_) {
      await Hive.deleteBoxFromDisk(AppConstants.hiveBoxFavorites);
      return Hive.openBox<FavoriteMediaModel>(AppConstants.hiveBoxFavorites);
    }
  }
}
