import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:popular_movies/core/domain/entities/tv_show.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/core/widgets/app_shimmer.dart';
import 'package:popular_movies/core/widgets/favorite_toggle_badge.dart';
import 'package:popular_movies/core/widgets/media_card_placeholder.dart';
import 'package:popular_movies/core/widgets/media_poster_tile.dart';
import 'package:popular_movies/core/widgets/media_rating_badge.dart';
import 'package:popular_movies/features/home/presentation/bloc/home_state.dart';
import 'package:popular_movies/features/home/presentation/widgets/home_poster_card.dart';
import 'package:popular_movies/features/home/presentation/widgets/popular_tv_shows_section.dart';
import 'package:popular_movies/features/watchlist/presentation/widgets/watchlist_toggle_badge.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

void main() {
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

  Widget buildTestableSection({
    List<TvShow> shows = const [],
    Set<int> favoriteIds = const {},
    HomeLoadStatus status = HomeLoadStatus.success,
    String? errorMessage,
    VoidCallback? onSeeAllTap,
    ValueChanged<TvShow>? onShowTap,
    ValueChanged<TvShow>? onFavoriteToggle,
    VoidCallback? onRetry,
    ThemeData? theme,
    Locale? locale,
  }) {
    final body = PopularTvShowsSection(
      shows: shows,
      favoriteIds: favoriteIds,
      status: status,
      errorMessage: errorMessage,
      onSeeAllTap: onSeeAllTap ?? () {},
      onShowTap: onShowTap ?? (_) {},
      onFavoriteToggle: onFavoriteToggle ?? (_) {},
      onRetry: onRetry,
      baseDelay: Duration.zero,
      step: Duration.zero,
    );

    return MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme ?? AppTheme.lightTheme(),
        home: Scaffold(body: SingleChildScrollView(child: body)),
      ),
    );
  }

  testWidgets('renders shimmer placeholders while loading', (tester) async {
    await tester.pumpWidget(
      buildTestableSection(status: HomeLoadStatus.loading),
    );

    expect(find.byType(AppShimmer), findsWidgets);
    expect(find.byType(MediaCardPlaceholder), findsWidgets);
    expect(find.text('Popular TV Shows'), findsOneWidget);
  });

  for (final entry in <String, ThemeData>{
    'Light Mode': AppTheme.lightTheme(),
    'Dark Mode': AppTheme.darkTheme(),
  }.entries) {
    testWidgets(
      'renders HomePosterCard with rating and favorite on same top row in ${entry.key}',
      (tester) async {
        TvShow? tappedShow;
        TvShow? favoritedShow;
        var seeAllTapped = false;

        await tester.pumpWidget(
          buildTestableSection(
            shows: const [tBreakingBad, tUnratedShow],
            favoriteIds: const {1396},
            theme: entry.value,
            onShowTap: (show) => tappedShow = show,
            onFavoriteToggle: (show) => favoritedShow = show,
            onSeeAllTap: () => seeAllTapped = true,
          ),
        );

        expect(find.byType(HomePosterCard), findsNWidgets(2));
        expect(find.byType(MediaPosterTile), findsNWidgets(2));
        expect(find.byType(MediaRatingBadge), findsNWidgets(2));
        expect(find.byType(FavoriteToggleBadge), findsNWidgets(2));
        expect(find.byType(WatchlistToggleBadge), findsNothing);

        // Verify card size matches PopularMovieCard (150x200 on mobile).
        final firstPosterSize = tester.getSize(
          find.byType(MediaPosterTile).first,
        );
        expect(firstPosterSize, const Size(150, 200));

        // Verify rating badge and favorite toggle are aligned on the same row.
        final ratingCenterY = tester
            .getCenter(find.byType(MediaRatingBadge).first)
            .dy;
        final favoriteCenterY = tester
            .getCenter(find.byType(FavoriteToggleBadge).first)
            .dy;
        expect((ratingCenterY - favoriteCenterY).abs(), lessThan(1.0));

        expect(find.text('Breaking Bad'), findsOneWidget);
        expect(find.text('2008 \u00B7 English'), findsOneWidget);
        expect(find.text('8.9'), findsOneWidget);
        expect(find.text('Upcoming Series'), findsOneWidget);
        expect(find.text('2026 \u00B7 Japanese'), findsOneWidget);
        expect(find.text(AppString.notAvailable), findsOneWidget);

        // Tapping favorite toggles without triggering card navigation.
        await tester.tap(find.byType(FavoriteToggleBadge).first);
        await tester.pump();
        expect(favoritedShow, tBreakingBad);
        expect(tappedShow, isNull);

        await tester.tap(find.text('Breaking Bad'));
        await tester.pump();
        expect(tappedShow, tBreakingBad);

        await tester.tap(find.text('See all'));
        await tester.pump();
        expect(seeAllTapped, isTrue);
      },
    );
  }

  testWidgets(
    'renders Arabic RTL on narrow phone (360x640) without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        buildTestableSection(
          shows: const [tBreakingBad, tUnratedShow],
          locale: const Locale('ar'),
        ),
      );

      expect(find.text('المسلسلات الأكثر رواجًا'), findsOneWidget);
      expect(find.text('عرض الكل'), findsOneWidget);
      expect(find.text('Breaking Bad'), findsOneWidget);
      expect(find.text('غير متوفر'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('renders tablet layout (768x1024) without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      buildTestableSection(
        shows: const [tBreakingBad, tUnratedShow],
        theme: AppTheme.darkTheme(),
      ),
    );

    expect(find.byType(HomePosterCard), findsNWidgets(2));
    expect(find.byType(MediaPosterTile), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders error state with retry and empty state', (tester) async {
    var retried = false;

    await tester.pumpWidget(
      buildTestableSection(
        status: HomeLoadStatus.failure,
        errorMessage: AppString.noInternetConnection,
        onRetry: () => retried = true,
      ),
    );

    expect(find.text(AppString.noInternetConnection), findsOneWidget);
    await tester.tap(find.text(AppString.retry));
    await tester.pump();
    expect(retried, isTrue);

    await tester.pumpWidget(
      buildTestableSection(
        status: HomeLoadStatus.success,
        shows: const [],
      ),
    );

    expect(find.text('No TV shows found'), findsOneWidget);
  });
}
