import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/features/favorites/domain/entities/favorite_media.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_event.dart';
import 'package:popular_movies/features/favorites/presentation/bloc/favorites_state.dart';
import 'package:popular_movies/features/favorites/presentation/favorites_screen.dart';
import 'package:popular_movies/features/favorites/presentation/widgets/favorites_empty_view.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

class _MockFavoritesBloc extends MockBloc<FavoritesEvent, FavoritesState>
    implements FavoritesBloc {}

void main() {
  late _MockFavoritesBloc bloc;

  final tMovie1 = FavoriteMedia(
    id: 11,
    mediaType: MediaType.movie,
    title: 'Star Wars',
    overview: 'Princess Leia is captured by Imperial forces.',
    releaseDate: '1977-05-25',
    voteAverage: 8.2,
    voteCount: 20100,
    genres: const [
      Genre(id: 12, name: 'Adventure'),
      Genre(id: 878, name: 'Sci-Fi'),
    ],
    runtimeMinutes: 121,
    savedAt: DateTime.fromMillisecondsSinceEpoch(3000),
    languageCode: 'en',
  );

  final tMovie2 = FavoriteMedia(
    id: 12,
    mediaType: MediaType.movie,
    title: 'Nightfall',
    overview: 'A neon-lit cat-and-mouse chase.',
    releaseDate: '2024-03-10',
    voteAverage: 8.4,
    voteCount: 1500,
    genres: const [Genre(id: 53, name: 'Thriller')],
    runtimeMinutes: 114,
    savedAt: DateTime.fromMillisecondsSinceEpoch(2000),
    languageCode: 'en',
  );

  final tMovie3 = FavoriteMedia(
    id: 13,
    mediaType: MediaType.movie,
    title: 'Alpine Horizon',
    overview: 'Two mountaineers confront an unforgiving winter ridge.',
    releaseDate: '2023-09-01',
    voteAverage: 7.9,
    voteCount: 800,
    genres: const [Genre(id: 18, name: 'Drama')],
    runtimeMinutes: 128,
    savedAt: DateTime.fromMillisecondsSinceEpoch(1000),
    languageCode: 'en',
  );

  setUp(() {
    bloc = _MockFavoritesBloc();
  });

  Widget buildTestableScreen({
    ThemeData? theme,
    Locale locale = const Locale('en'),
    VoidCallback? onExploreMovies,
    VoidCallback? onExploreTvShows,
  }) {
    return MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme ?? AppTheme.lightTheme(),
        home: BlocProvider<FavoritesBloc>.value(
          value: bloc,
          child: Scaffold(
            body: FavoritesView(
              onExploreMovies: onExploreMovies,
              onExploreTvShows: onExploreTvShows,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders header, saved count, and movie cards', (tester) async {
    when(() => bloc.state).thenReturn(
      FavoritesState(
        status: FavoritesStatus.success,
        movies: [tMovie1, tMovie2, tMovie3],
      ),
    );

    await tester.pumpWidget(buildTestableScreen());
    await tester.pumpAndSettle();

    expect(find.text('FAVORITES'), findsOneWidget);
    expect(find.text('Your Favorites'), findsOneWidget);
    expect(find.text('Movies'), findsOneWidget);
    expect(find.text('TV Shows'), findsOneWidget);
    expect(find.text('3 saved'), findsOneWidget);
    expect(find.text('Star Wars'), findsOneWidget);
    expect(find.text('2h 01m'), findsOneWidget);
    expect(find.text('Adventure'), findsOneWidget);
    expect(find.text('Sci-Fi'), findsOneWidget);
  });

  testWidgets('dispatches FavoritesMediaTypeChanged when TV Shows chip tapped', (
    tester,
  ) async {
    when(() => bloc.state).thenReturn(
      FavoritesState(
        status: FavoritesStatus.success,
        movies: [tMovie1],
      ),
    );

    await tester.pumpWidget(buildTestableScreen());
    await tester.tap(find.byKey(const ValueKey<String>('favorites_chip_tv')));
    await tester.pump();

    verify(() => bloc.add(const FavoritesMediaTypeChanged(MediaType.tv)))
        .called(1);
  });

  testWidgets('shows empty state with explore CTA for movies and TV shows', (
    tester,
  ) async {
    var exploredMovies = false;
    when(() => bloc.state).thenReturn(
      const FavoritesState(
        status: FavoritesStatus.success,
        selectedMediaType: MediaType.movie,
      ),
    );

    await tester.pumpWidget(
      buildTestableScreen(onExploreMovies: () => exploredMovies = true),
    );
    await tester.pumpAndSettle();

    expect(find.byType(FavoritesEmptyView), findsOneWidget);
    expect(find.text('No favorite movies yet'), findsOneWidget);
    await tester.tap(find.text('Explore Movies'));
    expect(exploredMovies, isTrue);
  });

  testWidgets('shows Undo SnackBar when item is removed', (tester) async {
    final initialState = FavoritesState(
      status: FavoritesStatus.success,
      movies: [tMovie1],
    );
    final removedState = initialState.copyWith(
      movies: const [],
      lastRemovedItem: tMovie1,
      removedNonce: 1,
    );

    whenListen(
      bloc,
      Stream<FavoritesState>.fromIterable([removedState]),
      initialState: initialState,
    );

    await tester.pumpWidget(buildTestableScreen());
    await tester.pumpAndSettle();

    expect(find.text('Removed Star Wars from favorites'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    verify(() => bloc.add(FavoritesItemRestored(tMovie1))).called(1);
  });

  testWidgets('renders cleanly in dark mode and Arabic RTL', (tester) async {
    when(() => bloc.state).thenReturn(
      FavoritesState(
        status: FavoritesStatus.success,
        movies: [tMovie1],
      ),
    );

    await tester.pumpWidget(
      buildTestableScreen(
        theme: AppTheme.darkTheme(),
        locale: const Locale('ar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('المفضلة'), findsOneWidget);
    expect(find.text('مفضلتك'), findsOneWidget);
  });

  testWidgets('shows guest merge dialog and dispatches Merge or Discard', (
    tester,
  ) async {
    const initialState = FavoritesState(status: FavoritesStatus.success);
    final promptState = initialState.copyWith(pendingGuestMergeCount: 2);

    whenListen(
      bloc,
      Stream<FavoritesState>.fromIterable([promptState]),
      initialState: initialState,
    );

    await tester.pumpWidget(buildTestableScreen());
    await tester.pumpAndSettle();

    expect(find.text('Keep guest favorites?'), findsOneWidget);
    expect(find.text('Merge'), findsOneWidget);
    expect(find.text('Discard'), findsOneWidget);

    await tester.tap(find.text('Merge'));
    await tester.pumpAndSettle();

    verify(() => bloc.add(const FavoritesGuestMergeAccepted())).called(1);
  });
}
