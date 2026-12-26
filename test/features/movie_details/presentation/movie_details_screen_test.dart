import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/l10n/app_localizations.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/widgets/details/media_details_error_view.dart';
import 'package:popular_movies/core/widgets/details/media_details_shimmer.dart';
import 'package:popular_movies/features/movie_details/domain/entities/movie_details.dart';
import 'package:popular_movies/features/movie_details/presentation/bloc/movie_details_bloc.dart';
import 'package:popular_movies/features/movie_details/presentation/bloc/movie_details_event.dart';
import 'package:popular_movies/features/movie_details/presentation/bloc/movie_details_state.dart';
import 'package:popular_movies/features/movie_details/presentation/movie_details_screen.dart';

class MockMovieDetailsBloc
    extends MockBloc<MovieDetailsEvent, MovieDetailsState>
    implements MovieDetailsBloc {}

void main() {
  late MockMovieDetailsBloc bloc;

  const tMovieId = 1595124;

  const tLoadedDetails = MovieDetails(
    id: tMovieId,
    title: 'Steps',
    tagline: 'At midnight, we ride.',
    overview: 'A misunderstood stepsister teams up with Cinderella.',
    releaseDate: '2026-11-20',
    runtime: 107,
    status: 'Released',
    voteAverage: 7.442,
    voteCount: 257,
    genres: [
      Genre(id: 16, name: 'Animation'),
      Genre(id: 10751, name: 'Family'),
    ],
    productionCompanies: [
      ProductionCompany(
        id: 24022,
        name: 'Paper Kite Productions',
        originCountry: 'US',
      ),
      ProductionCompany(
        id: 171251,
        name: 'Netflix Animation Studios',
        originCountry: 'US',
      ),
    ],
    spokenLanguages: [
      SpokenLanguage(englishName: 'English', iso6391: 'en', name: 'English'),
    ],
  );

  setUp(() {
    bloc = MockMovieDetailsBloc();
  });

  Widget buildTestableScreen({ThemeData? theme}) {
    return MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme ?? AppTheme.lightTheme(),
        home: BlocProvider<MovieDetailsBloc>.value(
          value: bloc,
          child: const MovieDetailsScreen(),
        ),
      ),
    );
  }

  testWidgets('renders MediaDetailsShimmer during initial/loading state', (
    tester,
  ) async {
    const loadingState = MovieDetailsState(
      movieId: tMovieId,
      status: MovieDetailsLoadStatus.loading,
    );
    when(() => bloc.state).thenReturn(loadingState);
    whenListen(
      bloc,
      const Stream<MovieDetailsState>.empty(),
      initialState: loadingState,
    );

    await tester.pumpWidget(buildTestableScreen());

    expect(find.byType(MediaDetailsShimmer), findsOneWidget);
  });

  for (final entry in <String, ThemeData>{
    'Light Mode': AppTheme.lightTheme(),
    'Dark Mode': AppTheme.darkTheme(),
  }.entries) {
    testWidgets(
      'renders loaded movie details and toggles favorite in ${entry.key}',
      (tester) async {
        const successState = MovieDetailsState(
          movieId: tMovieId,
          status: MovieDetailsLoadStatus.success,
          details: tLoadedDetails,
          isFavorite: false,
        );
        when(() => bloc.state).thenReturn(successState);
        whenListen(
          bloc,
          const Stream<MovieDetailsState>.empty(),
          initialState: successState,
        );

        await tester.pumpWidget(buildTestableScreen(theme: entry.value));

        expect(find.text('Steps'), findsOneWidget);
        expect(find.text('At midnight, we ride.'), findsOneWidget);
        expect(find.text('7.4'), findsOneWidget);
        expect(find.text('2026 \u00B7 Released'), findsOneWidget);
        expect(find.text('Animation'), findsOneWidget);
        expect(find.text('Family'), findsOneWidget);
        expect(find.text('1h 47m'), findsOneWidget);
        expect(find.text('English'), findsOneWidget);
        expect(find.text('257'), findsOneWidget);
        expect(
          find.text('Paper Kite Productions \u00B7 Netflix Animation Studios'),
          findsOneWidget,
        );
        expect(find.text(AppString.visitHomepage), findsOneWidget);

        await tester.tap(find.byTooltip(AppString.toggleFavorite));
        await tester.pump();

        verify(() => bloc.add(const MovieDetailsFavoriteToggled())).called(1);
      },
    );
  }

  testWidgets('displays N/A rating when voteCount is 0 and hides attribution', (
    tester,
  ) async {
    const unratedDetails = MovieDetails(
      id: 999,
      title: 'Upcoming Film',
      voteAverage: 0,
      voteCount: 0,
    );
    const successState = MovieDetailsState(
      movieId: 999,
      status: MovieDetailsLoadStatus.success,
      details: unratedDetails,
    );
    when(() => bloc.state).thenReturn(successState);
    whenListen(
      bloc,
      const Stream<MovieDetailsState>.empty(),
      initialState: successState,
    );

    await tester.pumpWidget(buildTestableScreen(theme: AppTheme.darkTheme()));

    expect(find.text('Upcoming Film'), findsOneWidget);
    expect(find.text(AppString.productionLabel), findsNothing);
    expect(find.text(AppString.collectionLabel), findsNothing);
    expect(find.text('0'), findsNothing);
    expect(find.text(AppString.notAvailable), findsWidgets);
  });

  testWidgets('renders MediaDetailsErrorView with Retry for valid movieId', (
    tester,
  ) async {
    const validIdErrorState = MovieDetailsState(
      movieId: tMovieId,
      status: MovieDetailsLoadStatus.failure,
      errorMessage: AppString.noInternetConnection,
    );
    when(() => bloc.state).thenReturn(validIdErrorState);
    whenListen(
      bloc,
      const Stream<MovieDetailsState>.empty(),
      initialState: validIdErrorState,
    );

    await tester.pumpWidget(buildTestableScreen());

    expect(find.byType(MediaDetailsErrorView), findsOneWidget);
    expect(find.text(AppString.retry), findsOneWidget);

    await tester.tap(find.text(AppString.retry));
    await tester.pump();
    verify(() => bloc.add(const MovieDetailsRefreshed())).called(1);
  });

  testWidgets('hides Retry button on MediaDetailsErrorView when movieId <= 0', (
    tester,
  ) async {
    const invalidIdErrorState = MovieDetailsState(
      movieId: 0,
      status: MovieDetailsLoadStatus.failure,
      errorMessage: AppString.failedToLoadMovieDetails,
    );
    when(() => bloc.state).thenReturn(invalidIdErrorState);
    whenListen(
      bloc,
      const Stream<MovieDetailsState>.empty(),
      initialState: invalidIdErrorState,
    );

    await tester.pumpWidget(buildTestableScreen(theme: AppTheme.darkTheme()));

    expect(find.byType(MediaDetailsErrorView), findsOneWidget);
    expect(find.text(AppString.retry), findsNothing);
  });

  testWidgets(
    'shows SnackBar on refresh error without unmounting loaded details',
    (tester) async {
      final controller = StreamController<MovieDetailsState>();
      addTearDown(controller.close);

      const initialState = MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.success,
        details: tLoadedDetails,
      );
      when(() => bloc.state).thenReturn(initialState);
      whenListen(bloc, controller.stream, initialState: initialState);

      await tester.pumpWidget(buildTestableScreen());
      expect(find.text('Steps'), findsOneWidget);

      const refreshFailedState = MovieDetailsState(
        movieId: tMovieId,
        status: MovieDetailsLoadStatus.success,
        details: tLoadedDetails,
        refreshErrorMessage: AppString.noInternetConnection,
        refreshErrorNonce: 1,
      );
      when(() => bloc.state).thenReturn(refreshFailedState);
      controller.add(refreshFailedState);
      await tester.pump();

      expect(find.text('Steps'), findsOneWidget);
      expect(find.text(AppString.noInternetConnection), findsOneWidget);
    },
  );
}
