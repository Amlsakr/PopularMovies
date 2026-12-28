import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/domain/entities/media_type.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/l10n/app_localizations.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/widgets/details/media_details_error_view.dart';
import 'package:popular_movies/core/widgets/details/media_details_shimmer.dart';
import 'package:popular_movies/features/tv_show_details/domain/entities/tv_show_details.dart';
import 'package:popular_movies/features/tv_show_details/presentation/bloc/tv_show_details_bloc.dart';
import 'package:popular_movies/features/tv_show_details/presentation/bloc/tv_show_details_event.dart';
import 'package:popular_movies/features/tv_show_details/presentation/bloc/tv_show_details_state.dart';
import 'package:popular_movies/features/tv_show_details/presentation/tv_show_details_screen.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:popular_movies/features/watchlist/presentation/cubit/watchlist_state.dart';

class MockTvShowDetailsBloc
    extends MockBloc<TvShowDetailsEvent, TvShowDetailsState>
    implements TvShowDetailsBloc {}

class MockWatchlistCubit extends MockCubit<WatchlistState>
    implements WatchlistCubit {}

void main() {
  late MockTvShowDetailsBloc bloc;
  late MockWatchlistCubit watchlistCubit;

  const tTvId = 202250;

  const tLoadedDetails = TvShowDetails(
    id: tTvId,
    name: 'Dirty Linen',
    overview:
        'To exact vengeance, a young woman infiltrates the household of an influential family as a housemaid.',
    firstAirDate: '2023-01-23',
    lastAirDate: '2023-08-25',
    episodeRunTime: [30],
    numberOfSeasons: 2,
    numberOfEpisodes: 153,
    status: 'Ended',
    type: 'Scripted',
    voteAverage: 6.6,
    voteCount: 107,
    genres: [
      Genre(id: 18, name: 'Drama'),
      Genre(id: 9648, name: 'Mystery'),
    ],
    spokenLanguages: [
      SpokenLanguage(englishName: 'Tagalog', iso6391: 'tl', name: ''),
      SpokenLanguage(englishName: 'English', iso6391: 'en', name: 'English'),
    ],
    createdBy: [TvCreator(id: 1262761, name: 'Onat Diaz')],
    networks: [
      TvNetwork(id: 42, name: 'TV5'),
      TvNetwork(id: 3920, name: 'Kapamilya Channel'),
    ],
    productionCompanies: [
      ProductionCompany(
        id: 80844,
        name: 'Dreamscape Entertainment Television',
        originCountry: 'PH',
      ),
      ProductionCompany(
        id: 162722,
        name: 'ABS-CBN Studios',
        originCountry: 'PH',
      ),
    ],
    seasons: [
      TvSeason(
        id: 294181,
        name: 'Season 1',
        airDate: '2023-01-23',
        episodeCount: 73,
        seasonNumber: 1,
        voteAverage: 8.5,
      ),
      TvSeason(
        id: 338907,
        name: 'Season 2',
        airDate: '2023-05-08',
        episodeCount: 80,
        seasonNumber: 2,
        voteAverage: 0,
      ),
    ],
    lastEpisodeToAir: TvEpisodeSummary(
      id: 4610502,
      name: 'Explosive Ending',
      overview:
          "Aidan rushes to save Leona from Alexa's vengeful wrath, until he learns the horrifying truth about Olivia's death.",
      airDate: '2023-08-25',
      episodeNumber: 80,
      seasonNumber: 2,
      episodeType: 'finale',
      runtime: 38,
    ),
  );

  setUpAll(() {
    registerFallbackValue(MediaType.tv);
  });

  setUp(() {
    bloc = MockTvShowDetailsBloc();
    watchlistCubit = MockWatchlistCubit();
    when(() => watchlistCubit.state).thenReturn(const WatchlistState());
    whenListen(
      watchlistCubit,
      const Stream<WatchlistState>.empty(),
      initialState: const WatchlistState(),
    );
    when(
      () => watchlistCubit.toggleWatchlist(
        mediaType: any(named: 'mediaType'),
        mediaId: any(named: 'mediaId'),
        item: any(named: 'item'),
      ),
    ).thenAnswer((_) async {});
  });

  Widget buildTestableScreen({ThemeData? theme}) {
    return MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme ?? AppTheme.lightTheme(),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<TvShowDetailsBloc>.value(value: bloc),
            BlocProvider<WatchlistCubit>.value(value: watchlistCubit),
          ],
          child: const TvShowDetailsScreen(),
        ),
      ),
    );
  }

  testWidgets('renders MediaDetailsShimmer during initial/loading state', (
    tester,
  ) async {
    const loadingState = TvShowDetailsState(
      tvId: tTvId,
      status: TvShowDetailsLoadStatus.loading,
    );
    when(() => bloc.state).thenReturn(loadingState);
    whenListen(
      bloc,
      const Stream<TvShowDetailsState>.empty(),
      initialState: loadingState,
    );

    await tester.pumpWidget(buildTestableScreen());

    expect(find.byType(MediaDetailsShimmer), findsOneWidget);
    expect(
      tester
          .widget<MediaDetailsShimmer>(find.byType(MediaDetailsShimmer))
          .includeSecondaryActionPlaceholder,
      isTrue,
    );
  });

  for (final entry in <String, ThemeData>{
    'Light Mode': AppTheme.lightTheme(),
    'Dark Mode': AppTheme.darkTheme(),
  }.entries) {
    testWidgets(
      'renders TV show details design sections and toggles favorite & watchlist in ${entry.key}',
      (tester) async {
        const successState = TvShowDetailsState(
          tvId: tTvId,
          status: TvShowDetailsLoadStatus.success,
          details: tLoadedDetails,
          isFavorite: false,
        );
        when(() => bloc.state).thenReturn(successState);
        whenListen(
          bloc,
          const Stream<TvShowDetailsState>.empty(),
          initialState: successState,
        );

        await tester.pumpWidget(buildTestableScreen(theme: entry.value));

        expect(find.text('Dirty Linen'), findsOneWidget);
        expect(find.text('6.6'), findsOneWidget);
        expect(find.text('2023 \u00B7 Ended'), findsOneWidget);
        expect(find.text('107 reviews \u00B7 Scripted'), findsOneWidget);
        expect(find.text('Drama'), findsOneWidget);
        expect(find.text('Mystery'), findsOneWidget);
        expect(find.text('Tagalog \u00B7 English'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
        expect(find.text('153'), findsOneWidget);
        expect(find.text('30m'), findsOneWidget);
        expect(find.text('Jan \u2013 Aug 2023'), findsOneWidget);
        expect(find.text('Season 1'), findsOneWidget);
        expect(find.text('\u2605 8.5'), findsOneWidget);
        expect(find.text('73 episodes \u00B7 Jan 2023'), findsOneWidget);
        expect(find.text('Season 2'), findsOneWidget);
        expect(find.text('Finale'), findsOneWidget);
        expect(find.text('80 episodes \u00B7 May 2023'), findsOneWidget);
        expect(find.text('Series Finale \u00B7 S2 E80'), findsOneWidget);
        expect(find.text('38m \u00B7 Aug 25, 2023'), findsOneWidget);
        expect(find.text('Explosive Ending'), findsOneWidget);
        expect(find.text('Onat Diaz'), findsOneWidget);
        expect(find.text('TV5 \u00B7 Kapamilya Channel'), findsOneWidget);
        expect(
          find.text(
            'Dreamscape Entertainment Television \u00B7 ABS-CBN Studios',
          ),
          findsOneWidget,
        );
        expect(find.text(AppString.addToWatchlist), findsOneWidget);

        await tester.tap(find.byTooltip(AppString.toggleFavorite));
        await tester.pump();
        verify(() => bloc.add(const TvShowDetailsFavoriteToggled())).called(1);

        await tester.ensureVisible(find.text(AppString.addToWatchlist));
        await tester.tap(find.text(AppString.addToWatchlist));
        await tester.pump();
        verify(
          () => watchlistCubit.toggleWatchlist(
            mediaType: MediaType.tv,
            mediaId: tTvId,
            item: any(named: 'item'),
          ),
        ).called(1);
      },
    );
  }

  testWidgets(
    'handles empty/null fields gracefully and hides seasons & attribution when absent',
    (tester) async {
      const sparseDetails = TvShowDetails(
        id: 777,
        name: 'Upcoming Series',
        voteAverage: 0,
        voteCount: 0,
      );
      const successState = TvShowDetailsState(
        tvId: 777,
        status: TvShowDetailsLoadStatus.success,
        details: sparseDetails,
      );
      when(() => watchlistCubit.state).thenReturn(
        const WatchlistState(bookmarkedKeys: {(MediaType.tv, 777)}),
      );
      when(() => bloc.state).thenReturn(successState);
      whenListen(
        bloc,
        const Stream<TvShowDetailsState>.empty(),
        initialState: successState,
      );

      await tester.pumpWidget(buildTestableScreen(theme: AppTheme.darkTheme()));

      expect(find.text('Upcoming Series'), findsOneWidget);
      expect(find.text(AppString.noTvOverviewAvailable), findsOneWidget);
      expect(find.text(AppString.createdByLabel), findsNothing);
      expect(find.text(AppString.networksLabel), findsNothing);
      expect(find.text(AppString.productionLabel), findsNothing);
      expect(find.text(AppString.inWatchlist), findsOneWidget);
      expect(find.text(AppString.notAvailable), findsWidgets);
    },
  );

  testWidgets('renders MediaDetailsErrorView with Retry for valid tvId', (
    tester,
  ) async {
    const validIdErrorState = TvShowDetailsState(
      tvId: tTvId,
      status: TvShowDetailsLoadStatus.failure,
      errorMessage: AppString.noInternetConnection,
    );
    when(() => bloc.state).thenReturn(validIdErrorState);
    whenListen(
      bloc,
      const Stream<TvShowDetailsState>.empty(),
      initialState: validIdErrorState,
    );

    await tester.pumpWidget(buildTestableScreen());

    expect(find.byType(MediaDetailsErrorView), findsOneWidget);
    expect(find.text(AppString.retry), findsOneWidget);

    await tester.tap(find.text(AppString.retry));
    await tester.pump();
    verify(() => bloc.add(const TvShowDetailsRefreshed())).called(1);
  });

  testWidgets('hides Retry button on MediaDetailsErrorView when tvId <= 0', (
    tester,
  ) async {
    const invalidIdErrorState = TvShowDetailsState(
      tvId: 0,
      status: TvShowDetailsLoadStatus.failure,
      errorMessage: AppString.failedToLoadTvShowDetails,
    );
    when(() => bloc.state).thenReturn(invalidIdErrorState);
    whenListen(
      bloc,
      const Stream<TvShowDetailsState>.empty(),
      initialState: invalidIdErrorState,
    );

    await tester.pumpWidget(buildTestableScreen(theme: AppTheme.darkTheme()));

    expect(find.byType(MediaDetailsErrorView), findsOneWidget);
    expect(find.text(AppString.retry), findsNothing);
  });

  testWidgets(
    'shows SnackBar on refresh error without unmounting loaded details',
    (tester) async {
      final controller = StreamController<TvShowDetailsState>();
      addTearDown(controller.close);

      const initialState = TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tLoadedDetails,
      );
      when(() => bloc.state).thenReturn(initialState);
      whenListen(bloc, controller.stream, initialState: initialState);

      await tester.pumpWidget(buildTestableScreen());
      expect(find.text('Dirty Linen'), findsOneWidget);

      const refreshFailedState = TvShowDetailsState(
        tvId: tTvId,
        status: TvShowDetailsLoadStatus.success,
        details: tLoadedDetails,
        refreshErrorMessage: AppString.noInternetConnection,
        refreshErrorNonce: 1,
      );
      when(() => bloc.state).thenReturn(refreshFailedState);
      controller.add(refreshFailedState);
      await tester.pump();

      expect(find.text('Dirty Linen'), findsOneWidget);
      expect(find.text(AppString.noInternetConnection), findsOneWidget);
    },
  );

  testWidgets(
    'shows Latest Ep Run label, Next Episode card, and filters/orders seasons',
    (tester) async {
      const ongoingDetails = TvShowDetails(
        id: 555,
        name: 'Ongoing Show',
        status: 'Returning Series',
        episodeRunTime: [],
        numberOfSeasons: 2,
        numberOfEpisodes: 20,
        seasons: [
          TvSeason(id: 1, name: 'Specials', seasonNumber: 0, episodeCount: 2),
          TvSeason(
            id: 2,
            name: 'Empty Season',
            seasonNumber: 3,
            episodeCount: 0,
          ),
          TvSeason(id: 3, name: 'Season 1', seasonNumber: 1, episodeCount: 10),
        ],
        lastEpisodeToAir: TvEpisodeSummary(
          id: 101,
          name: 'Midpoint',
          episodeNumber: 10,
          seasonNumber: 1,
          runtime: 44,
        ),
        nextEpisodeToAir: TvEpisodeSummary(
          id: 102,
          name: 'Return',
          episodeNumber: 1,
          seasonNumber: 2,
          airDate: '2027-01-10',
        ),
      );

      expect(ongoingDetails.isRuntimeFromLastEpisode, isTrue);
      expect(ongoingDetails.orderedDisplaySeasons.map((s) => s.name).toList(), [
        'Season 1',
        'Specials',
      ]);

      const state = TvShowDetailsState(
        tvId: 555,
        status: TvShowDetailsLoadStatus.success,
        details: ongoingDetails,
      );
      when(() => bloc.state).thenReturn(state);
      whenListen(
        bloc,
        const Stream<TvShowDetailsState>.empty(),
        initialState: state,
      );

      await tester.pumpWidget(buildTestableScreen());

      expect(find.text(AppString.latestRunLabel), findsOneWidget);
      expect(find.text('44m'), findsWidgets);
      expect(find.text('Empty Season'), findsNothing);
      expect(find.text('Next Episode \u00B7 S2 E1'), findsOneWidget);
      expect(find.text('Return'), findsOneWidget);
      expect(find.text('Jan 10, 2027'), findsOneWidget);
    },
  );
}
