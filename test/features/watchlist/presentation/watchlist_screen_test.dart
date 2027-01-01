import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/domain/entities/paginated_result.dart';
import 'package:popular_movies/core/error/result.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:popular_movies/features/watchlist/domain/entities/watchlist_media.dart';
import 'package:popular_movies/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:popular_movies/features/watchlist/presentation/watchlist_screen.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class _MockWatchlistRepository extends Mock implements WatchlistRepository {}

class _MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

void main() {
  late _MockWatchlistRepository repository;
  late WatchlistCubit cubit;

  setUpAll(() {
    registerFallbackValue(MediaType.movie);
  });

  setUp(() {
    repository = _MockWatchlistRepository();
    cubit = WatchlistCubit(repository);
  });

  tearDown(() => cubit.close());

  Widget buildApp({Locale locale = const Locale('en'), bool dark = false}) {
    return MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: BlocProvider<WatchlistCubit>.value(
        value: cubit,
        child: const WatchlistScreen(),
      ),
    );
  }

  testWidgets('renders watchlist movie cards and switches to TV tab', (
    tester,
  ) async {
    when(
      () => repository.getWatchlist(mediaType: MediaType.movie, page: 1),
    ).thenAnswer(
      (_) async => const Result.success(
        PaginatedResult(
          page: 1,
          totalPages: 1,
          totalResults: 1,
          items: [
            WatchlistMedia(
              id: 550,
              mediaType: MediaType.movie,
              title: 'Fight Club',
              overview: 'A gripping thriller.',
              voteAverage: 8.4,
            ),
          ],
        ),
      ),
    );
    when(
      () => repository.getWatchlist(mediaType: MediaType.tv, page: 1),
    ).thenAnswer(
      (_) async => const Result.success(
        PaginatedResult(
          page: 1,
          totalPages: 1,
          totalResults: 0,
          items: [],
        ),
      ),
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Your Watchlist'), findsOneWidget);
    expect(find.text('Fight Club'), findsOneWidget);
    expect(find.text('1 to watch'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('watchlist_chip_tv')));
    await tester.pumpAndSettle();

    expect(find.text('No TV shows in your watchlist'), findsOneWidget);
  });

  testWidgets('renders cleanly in Arabic RTL dark mode', (tester) async {
    when(
      () => repository.getWatchlist(mediaType: MediaType.movie, page: 1),
    ).thenAnswer(
      (_) async => const Result.success(
        PaginatedResult(
          page: 1,
          totalPages: 1,
          totalResults: 0,
          items: [],
        ),
      ),
    );

    await tester.pumpWidget(
      buildApp(locale: const Locale('ar'), dark: true),
    );
    await tester.pumpAndSettle();

    expect(find.text('لا توجد أفلام في قائمة المشاهدة'), findsOneWidget);
  });

  testWidgets('guest sees sign-in prompt and never calls watchlist API', (
    tester,
  ) async {
    final authCubit = _MockAuthCubit();
    when(() => authCubit.state).thenReturn(
      const AuthState(status: AuthStatus.guest),
    );

    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.lightTheme(),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthCubit>.value(value: authCubit),
            BlocProvider<WatchlistCubit>.value(value: cubit),
          ],
          child: const WatchlistScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
    verifyNever(
      () => repository.getWatchlist(
        mediaType: any(named: 'mediaType'),
        page: any(named: 'page'),
      ),
    );
  });
}
