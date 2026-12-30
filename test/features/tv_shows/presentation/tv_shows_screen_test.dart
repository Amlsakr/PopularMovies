import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';
import 'package:popular_movies/core/router/app_routes.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/widgets/app_error_view.dart';
import 'package:popular_movies/core/widgets/app_status_view.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_event.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_state.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_bloc.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_event.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_state.dart';
import 'package:popular_movies/features/home/presentation/home_screen.dart';
import 'package:popular_movies/features/all_tv_shows/domain/entities/tv_show_category.dart';
import 'package:popular_movies/features/all_tv_shows/presentation/bloc/tv_shows_bloc.dart';
import 'package:popular_movies/features/all_tv_shows/presentation/bloc/tv_shows_event.dart';
import 'package:popular_movies/features/all_tv_shows/presentation/bloc/tv_shows_state.dart';
import 'package:popular_movies/features/all_tv_shows/presentation/all_tv_shows_screen.dart';
import 'package:popular_movies/features/all_tv_shows/presentation/widgets/tv_show_grid_card.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class _MockTvShowsBloc extends MockBloc<TvShowsEvent, TvShowsState>
    implements TvShowsBloc {}

class _MockHomeBloc extends MockBloc<HomeEvent, HomeState>
    implements HomeBloc {}

class _MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

class _MockFavoritesBloc extends MockBloc<FavoritesEvent, FavoritesState>
    implements FavoritesBloc {}

void main() {
  late _MockTvShowsBloc bloc;

  const tBreakingBad = TvShow(
    id: 1396,
    name: 'Breaking Bad',
    overview: 'A chemistry teacher.',
    genreIds: [18, 80],
    firstAirDate: '2008-01-20',
    originalLanguage: 'en',
    voteAverage: 8.9,
    voteCount: 11543,
  );

  const tUnratedShow = TvShow(
    id: 901,
    name: 'Upcoming Series',
    overview: 'Coming soon.',
    genreIds: [18],
    firstAirDate: '2026-05-01',
    originalLanguage: 'ja',
    voteAverage: 0.0,
    voteCount: 0,
  );

  setUp(() {
    bloc = _MockTvShowsBloc();
  });

  Widget buildTestableScreen({ThemeData? theme, Locale? locale}) {
    return MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme ?? AppTheme.lightTheme(),
        home: BlocProvider<TvShowsBloc>.value(
          value: bloc,
          child: const TvShowsScreen(),
        ),
      ),
    );
  }

  testWidgets('renders TvShowGridCardShimmer placeholders while loading', (
    tester,
  ) async {
    const loadingState = TvShowsState(status: TvShowsStatus.loading);
    when(() => bloc.state).thenReturn(loadingState);
    whenListen(
      bloc,
      const Stream<TvShowsState>.empty(),
      initialState: loadingState,
    );

    await tester.pumpWidget(buildTestableScreen());

    expect(find.byType(TvShowGridCardShimmer), findsWidgets);
    expect(find.text('TV Shows'), findsOneWidget);
  });

  for (final entry in <String, ThemeData>{
    'Light Mode': AppTheme.lightTheme(),
    'Dark Mode': AppTheme.darkTheme(),
  }.entries) {
    testWidgets(
      'renders header, tabs, cards, unrated badge, and dispatches interactions in ${entry.key}',
      (tester) async {
        const loadedState = TvShowsState(
          selectedCategory: TvShowCategory.popular,
          status: TvShowsStatus.success,
          shows: [tBreakingBad, tUnratedShow],
          totalResults: 2,
        );
        when(() => bloc.state).thenReturn(loadedState);
        whenListen(
          bloc,
          const Stream<TvShowsState>.empty(),
          initialState: loadedState,
        );

        await tester.pumpWidget(buildTestableScreen(theme: entry.value));

        expect(find.text('TV Shows'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('tv_shows_back_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('tv_shows_search_button')),
          findsOneWidget,
        );
        expect(find.text('Airing Today'), findsOneWidget);
        expect(find.text('On The Air'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('tv_shows_tab_popular')),
          findsOneWidget,
        );
        expect(find.text('Top Rated'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('tv_shows_list_heading')),
          findsOneWidget,
        );
        expect(find.text('2 series'), findsOneWidget);

        expect(find.text('Breaking Bad'), findsOneWidget);
        expect(find.text('2008 \u00B7 English'), findsOneWidget);
        expect(find.text('8.9'), findsOneWidget);
        expect(find.text('Upcoming Series'), findsOneWidget);
        expect(find.text('2026 \u00B7 Japanese'), findsOneWidget);
        expect(find.text(AppString.notAvailable), findsOneWidget);

        final topRatedTab = find.byKey(
          const ValueKey<String>('tv_shows_tab_topRated'),
        );
        await tester.ensureVisible(topRatedTab);
        await tester.pumpAndSettle();
        await tester.tap(topRatedTab);
        await tester.pump();
        verify(
          () => bloc.add(const TvShowsCategoryChanged(TvShowCategory.topRated)),
        ).called(1);

        await tester.tap(find.byIcon(Icons.favorite_border_rounded).first);
        await tester.pump();
        verify(() => bloc.add(const TvShowsFavoriteToggled(1396))).called(1);
      },
    );
  }

  testWidgets(
    'tapping heart toggles without navigating; tapping card navigates with tvId',
    (tester) async {
      const loadedState = TvShowsState(
        selectedCategory: TvShowCategory.popular,
        status: TvShowsStatus.success,
        shows: [tBreakingBad],
        totalResults: 1,
      );
      when(() => bloc.state).thenReturn(loadedState);
      whenListen(
        bloc,
        const Stream<TvShowsState>.empty(),
        initialState: loadedState,
      );

      final navigatedPaths = <String>[];
      final router = GoRouter(
        initialLocation: AppRoutes.tvShows,
        routes: [
          GoRoute(
            path: AppRoutes.tvShows,
            builder: (_, _) => BlocProvider<TvShowsBloc>.value(
              value: bloc,
              child: const TvShowsScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.tvShowDetails,
            builder: (_, state) {
              final tvId = state.pathParameters['tvId'] ?? '';
              navigatedPaths.add(AppRoutes.tvShowDetailsPath(int.parse(tvId)));
              return Scaffold(body: Text('Details $tvId'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.lightTheme(),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.favorite_border_rounded).first);
      await tester.pumpAndSettle();
      verify(() => bloc.add(const TvShowsFavoriteToggled(1396))).called(1);
      expect(navigatedPaths, isEmpty);

      await tester.tap(find.text('Breaking Bad'));
      await tester.pumpAndSettle();
      expect(navigatedPaths, [AppRoutes.tvShowDetailsPath(1396)]);
      expect(find.text('Details 1396'), findsOneWidget);
    },
  );

  testWidgets('renders AppErrorView and dispatches retry on failure', (
    tester,
  ) async {
    const failureState = TvShowsState(
      status: TvShowsStatus.failure,
      errorMessage: AppString.noInternetConnection,
    );
    when(() => bloc.state).thenReturn(failureState);
    whenListen(
      bloc,
      const Stream<TvShowsState>.empty(),
      initialState: failureState,
    );

    await tester.pumpWidget(buildTestableScreen());

    expect(find.byType(AppErrorView), findsOneWidget);
    await tester.tap(find.text(AppString.retry));
    await tester.pump();
    verify(() => bloc.add(const TvShowsRefreshed())).called(1);
  });

  testWidgets('renders empty state AppStatusView and dispatches retry', (
    tester,
  ) async {
    const emptyState = TvShowsState(
      status: TvShowsStatus.success,
      shows: [],
      totalResults: 0,
    );
    when(() => bloc.state).thenReturn(emptyState);
    whenListen(
      bloc,
      const Stream<TvShowsState>.empty(),
      initialState: emptyState,
    );

    await tester.pumpWidget(buildTestableScreen(theme: AppTheme.darkTheme()));

    expect(find.byType(AppStatusView), findsOneWidget);
    expect(find.text('No TV shows found'), findsOneWidget);
    await tester.tap(find.text(AppString.retry));
    await tester.pump();
    verify(() => bloc.add(const TvShowsRefreshed())).called(1);
  });

  testWidgets('shows SnackBar on pagination error without hiding cards', (
    tester,
  ) async {
    final controller = StreamController<TvShowsState>();
    addTearDown(controller.close);

    const initialState = TvShowsState(
      status: TvShowsStatus.success,
      shows: [tBreakingBad],
      totalResults: 20,
      hasMore: true,
    );
    when(() => bloc.state).thenReturn(initialState);
    whenListen(bloc, controller.stream, initialState: initialState);

    await tester.pumpWidget(buildTestableScreen());
    expect(find.text('Breaking Bad'), findsOneWidget);

    const paginationFailedState = TvShowsState(
      status: TvShowsStatus.success,
      shows: [tBreakingBad],
      totalResults: 20,
      hasMore: true,
      paginationErrorMessage: AppString.noInternetConnection,
      paginationErrorNonce: 1,
    );
    when(() => bloc.state).thenReturn(paginationFailedState);
    controller.add(paginationFailedState);
    await tester.pump();

    expect(find.text('Breaking Bad'), findsOneWidget);
    expect(find.text(AppString.noInternetConnection), findsOneWidget);
  });

  testWidgets(
    'renders Arabic RTL localized title, tabs, plural count, and unrated badge without overflow on narrow phone',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const loadedState = TvShowsState(
        selectedCategory: TvShowCategory.popular,
        status: TvShowsStatus.success,
        shows: [tBreakingBad, tUnratedShow],
        totalResults: 2,
      );
      when(() => bloc.state).thenReturn(loadedState);
      whenListen(
        bloc,
        const Stream<TvShowsState>.empty(),
        initialState: loadedState,
      );

      await tester.pumpWidget(buildTestableScreen(locale: const Locale('ar')));

      expect(find.text('المسلسلات'), findsOneWidget);
      expect(find.text('يُعرض اليوم'), findsOneWidget);
      expect(find.text('على الهواء'), findsOneWidget);
      expect(find.text('الأعلى تقييمًا'), findsOneWidget);
      expect(find.text('مسلسلان'), findsOneWidget);
      expect(find.text('غير متوفر'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'dispatches TvShowsNextPageRequested when scrolling near bottom',
    (tester) async {
      final manyShows = List<TvShow>.generate(
        12,
        (i) => TvShow(
          id: i + 1,
          name: 'Show ${i + 1}',
          overview: 'Overview ${i + 1}',
          genreIds: const [18],
          firstAirDate: '2024-01-01',
          originalLanguage: 'en',
          voteAverage: 8.0,
          voteCount: 100,
        ),
      );
      final loadedState = TvShowsState(
        selectedCategory: TvShowCategory.popular,
        status: TvShowsStatus.success,
        shows: manyShows,
        page: 1,
        totalResults: 40,
        hasMore: true,
      );
      when(() => bloc.state).thenReturn(loadedState);
      whenListen(
        bloc,
        const Stream<TvShowsState>.empty(),
        initialState: loadedState,
      );

      await tester.pumpWidget(buildTestableScreen());
      await tester.drag(find.byType(GridView), const Offset(0, -1800));
      await tester.pump();

      verify(
        () => bloc.add(const TvShowsNextPageRequested()),
      ).called(greaterThan(0));
    },
  );

  testWidgets('tapping See all on HomeScreen navigates to AppRoutes.tvShows', (
    tester,
  ) async {
    final homeBloc = _MockHomeBloc();
    final authCubit = _MockAuthCubit();
    final favoritesBloc = _MockFavoritesBloc();
    addTearDown(homeBloc.close);
    addTearDown(authCubit.close);
    addTearDown(favoritesBloc.close);

    const homeState = HomeState(
      moviesStatus: HomeLoadStatus.success,
      tvShowsStatus: HomeLoadStatus.success,
      tvShows: [tBreakingBad],
    );
    const authState = AuthState(status: AuthStatus.guest);
    const favoritesState = FavoritesState(status: FavoritesStatus.success);

    when(() => homeBloc.state).thenReturn(homeState);
    whenListen(
      homeBloc,
      const Stream<HomeState>.empty(),
      initialState: homeState,
    );
    when(() => authCubit.state).thenReturn(authState);
    whenListen(
      authCubit,
      const Stream<AuthState>.empty(),
      initialState: authState,
    );
    when(() => favoritesBloc.state).thenReturn(favoritesState);
    whenListen(
      favoritesBloc,
      const Stream<FavoritesState>.empty(),
      initialState: favoritesState,
    );

    final navigatedPaths = <String>[];
    final router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) => MultiBlocProvider(
            providers: [
              BlocProvider<HomeBloc>.value(value: homeBloc),
              BlocProvider<AuthCubit>.value(value: authCubit),
              BlocProvider<FavoritesBloc>.value(value: favoritesBloc),
            ],
            child: const HomeScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.tvShows,
          builder: (_, _) {
            navigatedPaths.add(AppRoutes.tvShows);
            return const Scaffold(body: Text('All TV Shows Route'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('See all'));
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    expect(navigatedPaths, [AppRoutes.tvShows]);
    expect(find.text('All TV Shows Route'), findsOneWidget);
  });
}
