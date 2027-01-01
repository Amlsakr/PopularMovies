import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/features/watchlist/presentation/widgets/watchlist_toggle_badge.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_state.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class _MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

class _MockWatchlistCubit extends MockCubit<WatchlistState>
    implements WatchlistCubit {}

void main() {
  late _MockAuthCubit authCubit;
  late _MockWatchlistCubit watchlistCubit;

  setUpAll(() {
    registerFallbackValue(MediaType.movie);
  });

  setUp(() {
    authCubit = _MockAuthCubit();
    watchlistCubit = _MockWatchlistCubit();
    when(() => watchlistCubit.state).thenReturn(const WatchlistState());
    when(
      () => watchlistCubit.toggleWatchlist(
        mediaType: any(named: 'mediaType'),
        mediaId: any(named: 'mediaId'),
        item: any(named: 'item'),
      ),
    ).thenAnswer((_) async {});
    when(() => authCubit.signInFromGuest()).thenAnswer((_) async {});
    when(() => authCubit.signInWithTmdb()).thenAnswer((_) async {});
  });

  Widget buildSubject() {
    return MaterialApp(
      theme: AppTheme.lightTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: MultiBlocProvider(
          providers: [
            BlocProvider<AuthCubit>.value(value: authCubit),
            BlocProvider<WatchlistCubit>.value(value: watchlistCubit),
          ],
          child: const Center(
            child: WatchlistToggleBadge(
              mediaType: MediaType.movie,
              mediaId: 550,
              title: 'Fight Club',
              size: 40,
              iconSize: 20,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('guest tap shows sign-in prompt without calling toggleWatchlist', (
    tester,
  ) async {
    when(() => authCubit.state).thenReturn(
      const AuthState(status: AuthStatus.guest),
    );

    await tester.pumpWidget(buildSubject());
    await tester.tap(find.byType(WatchlistToggleBadge));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    verifyNever(
      () => watchlistCubit.toggleWatchlist(
        mediaType: any(named: 'mediaType'),
        mediaId: any(named: 'mediaId'),
        item: any(named: 'item'),
      ),
    );

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    verify(() => authCubit.signInFromGuest()).called(1);
  });

  testWidgets(
    'unauthenticated tap shows sign-in prompt and calls signInWithTmdb',
    (tester) async {
      when(() => authCubit.state).thenReturn(
        const AuthState(status: AuthStatus.unauthenticated),
      );

      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byType(WatchlistToggleBadge));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      verifyNever(
        () => watchlistCubit.toggleWatchlist(
          mediaType: any(named: 'mediaType'),
          mediaId: any(named: 'mediaId'),
          item: any(named: 'item'),
        ),
      );

      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      verify(() => authCubit.signInWithTmdb()).called(1);
    },
  );
}
