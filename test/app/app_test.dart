import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/app/app.dart';
import 'package:popular_movies/app/locale_cubit.dart';
import 'package:popular_movies/app/theme_cubit.dart';
import 'package:popular_movies/core/di/injection_container.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/resources/language_manager.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/features/auth/domain/entities/tmdb_account.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_event.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_state.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_bloc.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_event.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_state.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

class _MockWatchlistCubit extends MockCubit<WatchlistState>
    implements WatchlistCubit {}

class _MockHomeBloc extends MockBloc<HomeEvent, HomeState>
    implements HomeBloc {}

class _MockFavoritesBloc extends MockBloc<FavoritesEvent, FavoritesState>
    implements FavoritesBloc {}

void main() {
  late _MockAuthCubit authCubit;
  late _MockWatchlistCubit watchlistCubit;
  late ThemeCubit themeCubit;
  late LocaleCubit localeCubit;
  late AppPreferences appPrefs;

  setUpAll(() {
    registerFallbackValue(MediaType.movie);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    appPrefs = AppPreferences(prefs);
    themeCubit = ThemeCubit(appPrefs);
    localeCubit = LocaleCubit(appPrefs);
    authCubit = _MockAuthCubit();
    watchlistCubit = _MockWatchlistCubit();

    when(() => authCubit.state).thenReturn(
      const AuthState(status: AuthStatus.unauthenticated),
    );
    when(() => watchlistCubit.state).thenReturn(const WatchlistState());
    when(() => watchlistCubit.clear()).thenReturn(null);
    when(
      () => watchlistCubit.syncAll(forceRefresh: any(named: 'forceRefresh')),
    ).thenAnswer((_) async {});
    when(
      () => watchlistCubit.loadTab(
        any(),
        forceRefresh: any(named: 'forceRefresh'),
        syncAllPages: any(named: 'syncAllPages'),
      ),
    ).thenAnswer((_) async {});
  });

  tearDown(() async {
    await themeCubit.close();
    await localeCubit.close();
  });

  Widget buildApp() => PrandanaApp(
    authCubit: authCubit,
    closeAuthCubitOnDispose: false,
    watchlistCubit: watchlistCubit,
    themeCubit: themeCubit,
    localeCubit: localeCubit,
  );

  testWidgets('switching ThemeCubit updates MaterialApp themeMode', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );

    await themeCubit.setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await themeCubit.setThemeMode(ThemeMode.light);
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
  });

  testWidgets('switching LocaleCubit flips Directionality LTR <-> RTL', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    Directionality getDir() => tester.widget<Directionality>(
      find.descendant(
        of: find.byType(MaterialApp),
        matching: find.byType(Directionality).first,
      ),
    );

    expect(getDir().textDirection, TextDirection.ltr);

    await localeCubit.setLocale(LanguageType.arabic);
    await tester.pumpAndSettle();
    expect(getDir().textDirection, TextDirection.rtl);

    await localeCubit.setLocale(LanguageType.english);
    await tester.pumpAndSettle();
    expect(getDir().textDirection, TextDirection.ltr);
  });

  testWidgets('logout / 401 transition clears WatchlistCubit', (tester) async {
    const account = TmdbAccount(id: 7, username: 'alice', name: 'Alice');
    final homeBloc = _MockHomeBloc();
    final favoritesBloc = _MockFavoritesBloc();
    when(() => homeBloc.state).thenReturn(const HomeState());
    when(() => favoritesBloc.state).thenReturn(const FavoritesState());
    if (!getIt.isRegistered<HomeBloc>()) {
      getIt.registerFactory<HomeBloc>(() => homeBloc);
    }
    if (!getIt.isRegistered<FavoritesBloc>()) {
      getIt.registerFactory<FavoritesBloc>(() => favoritesBloc);
    }
    addTearDown(() async {
      await getIt.reset();
    });

    final authController = StreamController<AuthState>.broadcast();
    addTearDown(authController.close);
    whenListen(
      authCubit,
      authController.stream,
      initialState: const AuthState(
        status: AuthStatus.authenticated,
        account: account,
      ),
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: buildApp(),
      ),
    );
    await tester.pump();
    authController.add(const AuthState(status: AuthStatus.unauthenticated));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));

    verify(() => watchlistCubit.clear()).called(1);
  });

  testWidgets('displays global SnackBar on Watchlist feedback & error', (
    tester,
  ) async {
    final watchlistController = StreamController<WatchlistState>.broadcast();
    addTearDown(watchlistController.close);
    whenListen(
      watchlistCubit,
      watchlistController.stream,
      initialState: const WatchlistState(),
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    watchlistController.add(
      const WatchlistState(
        feedbackType: WatchlistFeedbackType.added,
        feedbackNonce: 1,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Added to watchlist'), findsOneWidget);

    ScaffoldMessenger.of(
      tester.element(find.byType(SnackBar)),
    ).clearSnackBars();
    await tester.pumpAndSettle();

    watchlistController.add(
      const WatchlistState(
        feedbackType: WatchlistFeedbackType.added,
        feedbackNonce: 1,
        errorMessage: 'No internet connection',
        errorNonce: 1,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('No internet connection'), findsOneWidget);
  });
}
