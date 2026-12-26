import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/domain/entities/genre.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/l10n/app_localizations.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/widgets/details/media_details_error_view.dart';
import 'package:popular_movies/features/search/domain/entities/search_media_type.dart';
import 'package:popular_movies/features/search/domain/entities/search_result_item.dart';
import 'package:popular_movies/features/search/presentation/bloc/search_bloc.dart';
import 'package:popular_movies/features/search/presentation/bloc/search_event.dart';
import 'package:popular_movies/features/search/presentation/bloc/search_state.dart';
import 'package:popular_movies/features/search/presentation/search_screen.dart';
import 'package:popular_movies/features/search/presentation/widgets/search_empty_view.dart';
import 'package:popular_movies/features/search/presentation/widgets/search_result_card.dart';
import 'package:popular_movies/features/search/presentation/widgets/search_year_picker_dialog.dart';

class MockSearchBloc extends MockBloc<SearchEvent, SearchState>
    implements SearchBloc {}

void main() {
  late MockSearchBloc bloc;

  const tStarWars = SearchResultItem(
    id: 11,
    mediaType: SearchMediaType.movie,
    title: 'Star Wars',
    overview:
        'Princess Leia is captured by Imperial forces as Luke Skywalker and Han Solo unite to restore peace.',
    genres: [
      Genre(id: 28, name: 'Action'),
      Genre(id: 12, name: 'Adventure'),
      Genre(id: 878, name: 'Sci-Fi'),
      Genre(id: 14, name: 'Fantasy'),
      Genre(id: 10751, name: 'Family'),
    ],
    releaseDate: '1977-05-25',
    releaseYear: '1977',
    voteAverage: 8.2,
    voteCount: 20100,
    runtimeMinutes: 121,
  );

  const tEma = SearchResultItem(
    id: 505,
    mediaType: SearchMediaType.movie,
    title: 'Ema',
    overview: 'A dancer navigates art and family in Valparaiso.',
    genres: [Genre(id: 18, name: 'Drama')],
    releaseDate: '2019-09-26',
    releaseYear: '2019',
    voteAverage: 7.1,
    voteCount: 420,
    originalLanguage: 'es',
  );

  const tUnratedUpcoming = SearchResultItem(
    id: 901,
    mediaType: SearchMediaType.movie,
    title: 'Future Sci-Fi',
    overview: 'Unreleased film.',
    voteAverage: 0.0,
    voteCount: 0,
  );

  setUp(() {
    bloc = MockSearchBloc();
  });

  Widget buildTestableScreen({ThemeData? theme}) {
    return MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme ?? AppTheme.lightTheme(),
        home: BlocProvider<SearchBloc>.value(
          value: bloc,
          child: const SearchScreen(),
        ),
      ),
    );
  }

  testWidgets('renders SearchResultCardShimmer placeholders while loading', (
    tester,
  ) async {
    const loadingState = SearchState(status: SearchStatus.loading);
    when(() => bloc.state).thenReturn(loadingState);
    whenListen(
      bloc,
      const Stream<SearchState>.empty(),
      initialState: loadingState,
    );

    await tester.pumpWidget(buildTestableScreen());

    expect(find.byType(SearchResultCardShimmer), findsWidgets);
    expect(find.text(AppString.searchingLabel), findsOneWidget);
  });

  for (final entry in <String, ThemeData>{
    'Light Mode': AppTheme.lightTheme(),
    'Dark Mode': AppTheme.darkTheme(),
  }.entries) {
    testWidgets(
      'renders all genres on result cards, calendar YearPicker dialog, and interactions in ${entry.key}',
      (tester) async {
        const loadedState = SearchState(
          query: 'Star',
          selectedMediaType: SearchMediaType.movie,
          status: SearchStatus.success,
          results: [tStarWars, tEma],
          totalResults: 3,
        );
        when(() => bloc.state).thenReturn(loadedState);
        whenListen(
          bloc,
          const Stream<SearchState>.empty(),
          initialState: loadedState,
        );

        await tester.pumpWidget(buildTestableScreen(theme: entry.value));

        expect(find.text('3 results'), findsOneWidget);
        expect(find.text(AppString.resetFilters), findsOneWidget);
        expect(find.text('Star Wars'), findsOneWidget);
        expect(find.text('Movie \u00B7 1977'), findsOneWidget);
        expect(find.text('8.2'), findsOneWidget);

        // Verify all 5 genres are displayed (no truncation)
        expect(find.text('Action'), findsOneWidget);
        expect(find.text('Adventure'), findsOneWidget);
        expect(find.text('Sci-Fi'), findsOneWidget);
        expect(find.text('Fantasy'), findsOneWidget);
        expect(find.text('Family'), findsOneWidget);

        expect(find.text('2h 01m'), findsOneWidget);
        expect(find.text('Ema'), findsOneWidget);
        expect(find.text('420 reviews \u00B7 ES'), findsOneWidget);

        // Switch media filter chip to TV Shows
        await tester.tap(find.byKey(const ValueKey<String>('search_chip_tv')));
        await tester.pump();
        verify(
          () => bloc.add(const SearchMediaTypeChanged(SearchMediaType.tv)),
        ).called(1);

        // Open calendar YearPicker dialog when Any Year is active:
        // verify it opens scrolled directly to the current year (not 1900).
        final currentYear = DateTime.now().year;
        await tester.tap(
          find.byKey(const ValueKey<String>('search_year_trigger')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SearchYearPickerDialog), findsOneWidget);
        expect(find.text(currentYear.toString()), findsOneWidget);
        expect(find.text('1900'), findsNothing);

        await tester.tap(find.text((currentYear - 1).toString()));
        await tester.pumpAndSettle();
        verify(() => bloc.add(SearchYearChanged(currentYear - 1))).called(1);

        // Open calendar YearPicker dialog and clear back to Any Year
        await tester.tap(
          find.byKey(const ValueKey<String>('search_year_trigger')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('year_picker_any_year')),
        );
        await tester.pumpAndSettle();
        verify(() => bloc.add(const SearchYearChanged(null))).called(1);

        // Reset filters
        await tester.tap(
          find.byKey(const ValueKey<String>('search_reset_button')),
        );
        await tester.pump();
        verify(() => bloc.add(const SearchFiltersReset())).called(1);

        // Favorite toggle on first card
        await tester.tap(find.byIcon(Icons.favorite_border_rounded).first);
        await tester.pump();
        verify(
          () => bloc.add(const SearchFavoriteToggled(tStarWars)),
        ).called(1);
      },
    );
  }

  testWidgets('displays N/A rating when voteCount is 0', (tester) async {
    const unratedState = SearchState(
      status: SearchStatus.success,
      results: [tUnratedUpcoming],
      totalResults: 1,
    );
    when(() => bloc.state).thenReturn(unratedState);
    whenListen(
      bloc,
      const Stream<SearchState>.empty(),
      initialState: unratedState,
    );

    await tester.pumpWidget(buildTestableScreen());

    expect(find.text('Future Sci-Fi'), findsOneWidget);
    expect(find.text('1 result'), findsOneWidget);
    expect(find.text(AppString.notAvailable), findsOneWidget);
  });

  testWidgets('renders SearchEmptyView when results are empty', (tester) async {
    const emptyState = SearchState(
      query: 'zzzzzz',
      status: SearchStatus.success,
      results: [],
      totalResults: 0,
    );
    when(() => bloc.state).thenReturn(emptyState);
    whenListen(
      bloc,
      const Stream<SearchState>.empty(),
      initialState: emptyState,
    );

    await tester.pumpWidget(buildTestableScreen(theme: AppTheme.darkTheme()));

    expect(find.byType(SearchEmptyView), findsOneWidget);
    expect(find.text(AppString.noSearchResultsTitle), findsOneWidget);
  });

  testWidgets('renders MediaDetailsErrorView and dispatches retry on failure', (
    tester,
  ) async {
    const failureState = SearchState(
      status: SearchStatus.failure,
      errorMessage: AppString.noInternetConnection,
    );
    when(() => bloc.state).thenReturn(failureState);
    whenListen(
      bloc,
      const Stream<SearchState>.empty(),
      initialState: failureState,
    );

    await tester.pumpWidget(buildTestableScreen());

    expect(find.byType(MediaDetailsErrorView), findsOneWidget);
    await tester.tap(find.text(AppString.retry));
    await tester.pump();

    verify(() => bloc.add(const SearchRefreshed())).called(1);
  });

  testWidgets('shows SnackBar on pagination error without hiding results', (
    tester,
  ) async {
    final controller = StreamController<SearchState>();
    addTearDown(controller.close);

    const initialState = SearchState(
      status: SearchStatus.success,
      results: [tStarWars],
      totalResults: 20,
      hasMore: true,
    );
    when(() => bloc.state).thenReturn(initialState);
    whenListen(bloc, controller.stream, initialState: initialState);

    await tester.pumpWidget(buildTestableScreen());
    expect(find.text('Star Wars'), findsOneWidget);

    const paginationFailedState = SearchState(
      status: SearchStatus.success,
      results: [tStarWars],
      totalResults: 20,
      hasMore: true,
      paginationErrorMessage: AppString.noInternetConnection,
      paginationErrorNonce: 1,
    );
    when(() => bloc.state).thenReturn(paginationFailedState);
    controller.add(paginationFailedState);
    await tester.pump();

    expect(find.text('Star Wars'), findsOneWidget);
    expect(find.text(AppString.noInternetConnection), findsOneWidget);
  });
}
