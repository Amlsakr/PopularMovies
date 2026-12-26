import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/l10n/app_localizations.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/features/tv_show_details/domain/entities/tv_show_details.dart';
import 'package:popular_movies/features/tv_show_details/presentation/widgets/tv_show_seasons_section.dart';

void main() {
  testWidgets(
    'shows both Finale badge and rating when a finale season has a voteAverage',
    (tester) async {
      const details = TvShowDetails(
        id: 42,
        name: 'Rated Finale Show',
        status: 'Ended',
        seasons: [
          TvSeason(
            id: 1,
            name: 'Season 1',
            airDate: '2022-01-10',
            episodeCount: 10,
            seasonNumber: 1,
            voteAverage: 8.2,
          ),
          TvSeason(
            id: 2,
            name: 'Season 2',
            airDate: '2023-02-15',
            episodeCount: 12,
            seasonNumber: 2,
            voteAverage: 9.1,
          ),
        ],
        lastEpisodeToAir: TvEpisodeSummary(
          id: 200,
          name: 'Grand Finale',
          airDate: '2023-05-01',
          episodeNumber: 12,
          seasonNumber: 2,
          episodeType: 'finale',
          runtime: 55,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: TvShowSeasonsSection(
                seasons: details.orderedDisplaySeasons,
                isEnded: details.isEnded,
                finaleSeasonNumber: details.finaleSeasonNumber,
                firstAirDate: details.firstAirDate,
                lastAirDate: details.lastAirDate,
                inProduction: details.inProduction,
                lastEpisodeToAir: details.lastEpisodeToAir,
                nextEpisodeToAir: details.nextEpisodeToAir,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Season 2'), findsOneWidget);
      expect(find.text('\u2605 9.1'), findsOneWidget);
      expect(find.text(AppString.finaleLabel), findsOneWidget);
    },
  );

  testWidgets('activates 3-column grid when available width >= 480', (
    tester,
  ) async {
    const details = TvShowDetails(
      id: 77,
      name: 'Three Seasons Show',
      seasons: [
        TvSeason(id: 1, name: 'Season 1', episodeCount: 8, seasonNumber: 1),
        TvSeason(id: 2, name: 'Season 2', episodeCount: 8, seasonNumber: 2),
        TvSeason(id: 3, name: 'Season 3', episodeCount: 8, seasonNumber: 3),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.lightTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 680,
            child: TvShowSeasonsSection(
              seasons: details.orderedDisplaySeasons,
              isEnded: details.isEnded,
              finaleSeasonNumber: details.finaleSeasonNumber,
            ),
          ),
        ),
      ),
    );

    final s1Y = tester.getTopLeft(find.text('Season 1')).dy;
    final s2Y = tester.getTopLeft(find.text('Season 2')).dy;
    final s3Y = tester.getTopLeft(find.text('Season 3')).dy;
    expect(s1Y, s2Y);
    expect(s2Y, s3Y);
  });

  testWidgets(
    'does not badge Specials when finale episode has seasonNumber 0',
    (tester) async {
      const details = TvShowDetails(
        id: 88,
        name: 'Specials Guard Show',
        seasons: [
          TvSeason(id: 0, name: 'Specials', episodeCount: 2, seasonNumber: 0),
          TvSeason(id: 1, name: 'Season 1', episodeCount: 6, seasonNumber: 1),
        ],
        lastEpisodeToAir: TvEpisodeSummary(
          id: 10,
          name: 'Special Finale',
          episodeNumber: 2,
          seasonNumber: 0,
          episodeType: 'finale',
        ),
      );

      expect(details.finaleSeasonNumber, isNull);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: TvShowSeasonsSection(
              seasons: details.orderedDisplaySeasons,
              isEnded: details.isEnded,
              finaleSeasonNumber: details.finaleSeasonNumber,
              lastEpisodeToAir: details.lastEpisodeToAir,
            ),
          ),
        ),
      );

      expect(find.text(AppString.finaleLabel), findsNothing);
    },
  );

  testWidgets('hides near-zero ratings that would round to 0.0', (
    tester,
  ) async {
    const details = TvShowDetails(
      id: 90,
      name: 'Tiny Rating Show',
      seasons: [
        TvSeason(
          id: 1,
          name: 'Season 1',
          episodeCount: 6,
          seasonNumber: 1,
          voteAverage: 0.02,
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.lightTheme(),
        home: Scaffold(
          body: TvShowSeasonsSection(
            seasons: details.orderedDisplaySeasons,
            isEnded: details.isEnded,
            finaleSeasonNumber: details.finaleSeasonNumber,
          ),
        ),
      ),
    );

    expect(find.text('\u2605 0.0'), findsNothing);
  });

  testWidgets('formats Special episodes with Specials prefix', (tester) async {
    const details = TvShowDetails(
      id: 91,
      name: 'Special Episode Show',
      lastEpisodeToAir: TvEpisodeSummary(
        id: 500,
        name: 'Holiday Special',
        episodeNumber: 3,
        seasonNumber: 0,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.lightTheme(),
        home: Scaffold(
          body: TvShowSeasonsSection(
            seasons: details.orderedDisplaySeasons,
            isEnded: details.isEnded,
            finaleSeasonNumber: details.finaleSeasonNumber,
            lastEpisodeToAir: details.lastEpisodeToAir,
          ),
        ),
      ),
    );

    expect(find.text('Latest Episode \u00B7 Specials E3'), findsOneWidget);
  });

  test('orderedDisplaySeasons breaks seasonNumber ties by id', () {
    const details = TvShowDetails(
      id: 92,
      name: 'Tie Break Show',
      seasons: [
        TvSeason(id: 20, name: 'Second', episodeCount: 5, seasonNumber: 1),
        TvSeason(id: 10, name: 'First', episodeCount: 5, seasonNumber: 1),
      ],
    );

    expect(details.orderedDisplaySeasons.map((s) => s.id).toList(), [10, 20]);
  });
}
