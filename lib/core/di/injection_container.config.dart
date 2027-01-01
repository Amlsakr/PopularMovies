// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:hive/hive.dart' as _i979;
import 'package:hive_flutter/hive_flutter.dart' as _i986;
import 'package:injectable/injectable.dart' as _i526;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart'
    as _i161;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

import '../../app/locale_cubit.dart' as _i779;
import '../../app/theme_cubit.dart' as _i165;
import '../../features/auth/data/auth_repository.dart' as _i726;
import '../../features/auth/data/data_source/auth_remote_data_source.dart'
    as _i182;
import '../../features/auth/data/services/auth_external_flow_service.dart'
    as _i246;
import '../../features/auth/domain/repository/auth_repository.dart' as _i961;
import '../../features/auth/domain/services/auth_external_flow_service.dart'
    as _i426;
import '../../features/auth/presentation/cubit/auth_cubit.dart' as _i117;
import '../../features/favorites/data/datasource/favorites_local_data_source.dart'
    as _i766;
import '../../features/favorites/data/datasource/favorites_remote_data_source.dart'
    as _i820;
import '../../features/favorites/data/models/favorite_media_model.dart'
    as _i481;
import '../../features/favorites/data/repositories/favorites_repository_impl.dart'
    as _i144;
import '../../features/favorites/data/services/favorites_remote_sync.dart'
    as _i532;
import '../../features/favorites/domain/repositories/favorites_repository.dart'
    as _i212;
import '../../features/favorites/presentation/bloc/favorites_bloc.dart'
    as _i429;
import '../../features/home/data/data_source/home_local_data_source.dart'
    as _i537;
import '../../features/home/data/data_source/home_remote_data_source.dart'
    as _i283;
import '../../features/home/data/repositories/home_repository_impl.dart'
    as _i76;
import '../../features/home/domain/repositories/home_repository.dart' as _i0;
import '../../features/home/presentation/bloc/home_bloc.dart' as _i202;
import '../../features/movie_details/data/datasource/movie_details_local_data_source.dart'
    as _i1023;
import '../../features/movie_details/data/datasource/movie_details_remote_data_source.dart'
    as _i1001;
import '../../features/movie_details/data/repositories/movie_details_repository_impl.dart'
    as _i541;
import '../../features/movie_details/domain/repositories/movie_details_repository.dart'
    as _i1010;
import '../../features/movie_details/presentation/bloc/movie_details_bloc.dart'
    as _i1001;
import '../../features/search/data/datasource/search_local_data_source.dart'
    as _i227;
import '../../features/search/data/datasource/search_remote_data_source.dart'
    as _i628;
import '../../features/search/data/repositories/search_repository_impl.dart'
    as _i1017;
import '../../features/search/domain/repositories/search_repository.dart'
    as _i357;
import '../../features/search/presentation/bloc/search_bloc.dart' as _i552;
import '../../features/tv_show_details/data/datasource/tv_show_details_local_data_source.dart'
    as _i207;
import '../../features/tv_show_details/data/datasource/tv_show_details_remote_data_source.dart'
    as _i474;
import '../../features/tv_show_details/data/repositories/tv_show_details_repository_impl.dart'
    as _i1031;
import '../../features/tv_show_details/domain/repositories/tv_show_details_repository.dart'
    as _i515;
import '../../features/tv_show_details/presentation/bloc/tv_show_details_bloc.dart'
    as _i982;
import '../../features/all_tv_shows/data/datasource/tv_shows_local_data_source.dart'
    as _i797;
import '../../features/all_tv_shows/data/datasource/tv_shows_remote_data_source.dart'
    as _i667;
import '../../features/all_tv_shows/data/repositories/tv_shows_repository_impl.dart'
    as _i1002;
import '../../features/all_tv_shows/domain/repositories/tv_shows_repository.dart'
    as _i513;
import '../../features/all_tv_shows/presentation/bloc/tv_shows_bloc.dart'
    as _i977;
import '../../features/watchlist/data/datasource/watchlist_remote_data_source.dart'
    as _i319;
import '../../features/watchlist/data/repositories/watchlist_repository_impl.dart'
    as _i967;
import '../../features/watchlist/domain/repositories/watchlist_repository.dart'
    as _i974;
import '../../features/watchlist/presentation/cubit/watchlist_cubit.dart'
    as _i886;
import '../data/datasource/genre_local_data_source.dart' as _i125;
import '../data/datasource/genre_remote_data_source.dart' as _i837;
import '../data/repositories/genre_repository_impl.dart' as _i944;
import '../domain/repositories/genre_repository.dart' as _i413;
import '../network/auth_session_notifier.dart' as _i586;
import '../network/network_info.dart' as _i932;
import '../network/network_module.dart' as _i200;
import '../network/tmdb_account_session_resolver.dart' as _i1038;
import '../storage/app_preference.dart' as _i594;
import '../storage/secure_storage.dart' as _i619;
import '../storage/user_scoped_data_cleaner.dart' as _i731;
import 'register_module.dart' as _i291;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    final networkModule = _$NetworkModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.prefs,
      preResolve: true,
    );
    await gh.factoryAsync<_i986.Box<_i481.FavoriteMediaModel>>(
      () => registerModule.favoritesBox,
      preResolve: true,
    );
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => registerModule.secureStorage,
    );
    gh.lazySingleton<_i586.AuthSessionNotifier>(
      () => _i586.AuthSessionNotifier(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i161.InternetConnection>(
      () => networkModule.internetConnection,
    );
    gh.lazySingleton<_i246.AuthDeepLinkService>(
      () => _i246.AppLinksAuthDeepLinkService(),
    );
    gh.lazySingleton<_i594.AppPreferences>(
      () => _i594.AppPreferences(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i125.GenreLocalDataSource>(
      () => _i125.GenreLocalDataSourceImpl(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i246.AuthUrlLauncher>(
      () => _i246.UrlLauncherAuthUrlLauncher(),
    );
    gh.lazySingleton<_i619.SecureStorage>(
      () => _i619.SecureStorage(gh<_i558.FlutterSecureStorage>()),
    );
    gh.factory<_i779.LocaleCubit>(
      () => _i779.LocaleCubit(gh<_i594.AppPreferences>()),
    );
    gh.factory<_i165.ThemeCubit>(
      () => _i165.ThemeCubit(gh<_i594.AppPreferences>()),
    );
    gh.lazySingleton<_i932.NetworkInfo>(
      () => _i932.NetworkInfoImpl(gh<_i161.InternetConnection>()),
    );
    gh.lazySingleton<_i766.FavoritesLocalDataSource>(
      () => _i766.FavoritesLocalDataSourceImpl(
        gh<_i979.Box<_i481.FavoriteMediaModel>>(),
        gh<_i460.SharedPreferences>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i731.UserScopedDataCleaner>(
      () => registerModule.userScopedDataCleaner(
        gh<_i766.FavoritesLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i1038.TmdbAccountSessionResolver>(
      () => _i1038.TmdbAccountSessionResolver(
        gh<_i619.SecureStorage>(),
        gh<_i594.AppPreferences>(),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.dio(
        gh<_i619.SecureStorage>(),
        gh<_i586.AuthSessionNotifier>(),
        gh<_i594.AppPreferences>(),
        gh<_i731.UserScopedDataCleaner>(),
      ),
    );
    gh.lazySingleton<_i283.HomeRemoteDataSource>(
      () => _i283.HomeRemoteDataSourceImpl(
        gh<_i361.Dio>(),
        gh<_i594.AppPreferences>(),
      ),
    );
    gh.lazySingleton<_i227.SearchLocalDataSource>(
      () =>
          _i227.SearchLocalDataSourceImpl(gh<_i766.FavoritesLocalDataSource>()),
    );
    gh.lazySingleton<_i797.TvShowsLocalDataSource>(
      () => _i797.TvShowsLocalDataSourceImpl(
        gh<_i766.FavoritesLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i1023.MovieDetailsLocalDataSource>(
      () => _i1023.MovieDetailsLocalDataSourceImpl(
        gh<_i460.SharedPreferences>(),
        gh<_i766.FavoritesLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i207.TvShowDetailsLocalDataSource>(
      () => _i207.TvShowDetailsLocalDataSourceImpl(
        gh<_i460.SharedPreferences>(),
        gh<_i766.FavoritesLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i837.GenreRemoteDataSource>(
      () => _i837.GenreRemoteDataSourceImpl(
        gh<_i361.Dio>(),
        gh<_i594.AppPreferences>(),
      ),
    );
    gh.lazySingleton<_i537.HomeLocalDataSource>(
      () => _i537.HomeLocalDataSourceImpl(gh<_i766.FavoritesLocalDataSource>()),
    );
    gh.lazySingleton<_i667.TvShowsRemoteDataSource>(
      () => _i667.TvShowsRemoteDataSourceImpl(
        gh<_i361.Dio>(),
        gh<_i594.AppPreferences>(),
      ),
    );
    gh.lazySingleton<_i1001.MovieDetailsRemoteDataSource>(
      () => _i1001.MovieDetailsRemoteDataSourceImpl(
        gh<_i361.Dio>(),
        gh<_i594.AppPreferences>(),
      ),
    );
    gh.lazySingleton<_i628.SearchRemoteDataSource>(
      () => _i628.SearchRemoteDataSourceImpl(
        gh<_i361.Dio>(),
        gh<_i594.AppPreferences>(),
      ),
    );
    gh.lazySingleton<_i474.TvShowDetailsRemoteDataSource>(
      () => _i474.TvShowDetailsRemoteDataSourceImpl(
        gh<_i361.Dio>(),
        gh<_i594.AppPreferences>(),
      ),
    );
    gh.lazySingleton<_i182.AuthRemoteDataSource>(
      () => _i182.AuthRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i413.GenreRepository>(
      () => _i944.GenreRepositoryImpl(
        gh<_i837.GenreRemoteDataSource>(),
        gh<_i125.GenreLocalDataSource>(),
        gh<_i932.NetworkInfo>(),
        gh<_i594.AppPreferences>(),
      ),
    );
    gh.lazySingleton<_i0.HomeRepository>(
      () => _i76.HomeRepositoryImpl(
        gh<_i283.HomeRemoteDataSource>(),
        gh<_i537.HomeLocalDataSource>(),
        gh<_i413.GenreRepository>(),
        gh<_i932.NetworkInfo>(),
        gh<_i532.FavoritesRemoteSync>(),
      ),
    );
    gh.lazySingleton<_i513.TvShowsRepository>(
      () => _i1002.TvShowsRepositoryImpl(
        gh<_i667.TvShowsRemoteDataSource>(),
        gh<_i797.TvShowsLocalDataSource>(),
        gh<_i932.NetworkInfo>(),
        gh<_i413.GenreRepository>(),
        gh<_i532.FavoritesRemoteSync>(),
      ),
    );
    gh.factory<_i977.TvShowsBloc>(
      () => _i977.TvShowsBloc(gh<_i513.TvShowsRepository>()),
    );
    gh.lazySingleton<_i1010.MovieDetailsRepository>(
      () => _i541.MovieDetailsRepositoryImpl(
        gh<_i1001.MovieDetailsRemoteDataSource>(),
        gh<_i1023.MovieDetailsLocalDataSource>(),
        gh<_i932.NetworkInfo>(),
        gh<_i532.FavoritesRemoteSync>(),
      ),
    );
    gh.lazySingleton<_i319.WatchlistRemoteDataSource>(
      () => _i319.WatchlistRemoteDataSourceImpl(
        gh<_i361.Dio>(),
        gh<_i594.AppPreferences>(),
      ),
    );
    gh.lazySingleton<_i820.FavoritesRemoteDataSource>(
      () => _i820.FavoritesRemoteDataSourceImpl(
        gh<_i361.Dio>(),
        gh<_i594.AppPreferences>(),
      ),
    );
    gh.lazySingleton<_i357.SearchRepository>(
      () => _i1017.SearchRepositoryImpl(
        gh<_i628.SearchRemoteDataSource>(),
        gh<_i227.SearchLocalDataSource>(),
        gh<_i413.GenreRepository>(),
        gh<_i932.NetworkInfo>(),
        gh<_i532.FavoritesRemoteSync>(),
      ),
    );
    gh.lazySingleton<_i974.WatchlistRepository>(
      () => _i967.WatchlistRepositoryImpl(
        gh<_i319.WatchlistRemoteDataSource>(),
        gh<_i413.GenreRepository>(),
        gh<_i932.NetworkInfo>(),
        gh<_i619.SecureStorage>(),
        gh<_i594.AppPreferences>(),
        gh<_i1038.TmdbAccountSessionResolver>(),
      ),
    );
    gh.factory<_i1001.MovieDetailsBloc>(
      () => _i1001.MovieDetailsBloc(gh<_i1010.MovieDetailsRepository>()),
    );
    gh.lazySingleton<_i961.AuthRepository>(
      () => _i726.AuthRepositoryImpl(
        gh<_i182.AuthRemoteDataSource>(),
        gh<_i619.SecureStorage>(),
        gh<_i594.AppPreferences>(),
        gh<_i586.AuthSessionNotifier>(),
        gh<_i932.NetworkInfo>(),
        gh<_i731.UserScopedDataCleaner>(),
      ),
    );
    gh.factory<_i202.HomeBloc>(() => _i202.HomeBloc(gh<_i0.HomeRepository>()));
    gh.lazySingleton<_i515.TvShowDetailsRepository>(
      () => _i1031.TvShowDetailsRepositoryImpl(
        gh<_i474.TvShowDetailsRemoteDataSource>(),
        gh<_i207.TvShowDetailsLocalDataSource>(),
        gh<_i932.NetworkInfo>(),
        gh<_i532.FavoritesRemoteSync>(),
      ),
    );
    gh.factory<_i886.WatchlistCubit>(
      () => _i886.WatchlistCubit(gh<_i974.WatchlistRepository>()),
    );
    gh.lazySingleton<_i532.FavoritesRemoteSync>(
      () => _i532.FavoritesRemoteSync(
        gh<_i820.FavoritesRemoteDataSource>(),
        gh<_i619.SecureStorage>(),
        gh<_i594.AppPreferences>(),
        gh<_i932.NetworkInfo>(),
        gh<_i1038.TmdbAccountSessionResolver>(),
      ),
    );
    gh.lazySingleton<_i212.FavoritesRepository>(
      () => _i144.FavoritesRepositoryImpl(
        gh<_i766.FavoritesLocalDataSource>(),
        gh<_i1010.MovieDetailsRepository>(),
        gh<_i515.TvShowDetailsRepository>(),
        gh<_i413.GenreRepository>(),
        gh<_i932.NetworkInfo>(),
        gh<_i820.FavoritesRemoteDataSource>(),
        gh<_i532.FavoritesRemoteSync>(),
      ),
    );
    gh.factory<_i552.SearchBloc>(
      () => _i552.SearchBloc(gh<_i357.SearchRepository>()),
    );
    gh.lazySingleton<_i117.AuthCubit>(
      () => _i117.AuthCubit(
        gh<_i961.AuthRepository>(),
        gh<_i426.AuthDeepLinkService>(),
        gh<_i426.AuthUrlLauncher>(),
      ),
      dispose: (i) => i.close(),
    );
    gh.factory<_i982.TvShowDetailsBloc>(
      () => _i982.TvShowDetailsBloc(gh<_i515.TvShowDetailsRepository>()),
    );
    gh.factory<_i429.FavoritesBloc>(
      () => _i429.FavoritesBloc(gh<_i212.FavoritesRepository>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}

class _$NetworkModule extends _i200.NetworkModule {}
