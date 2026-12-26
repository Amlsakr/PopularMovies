import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:popular_movies/core/domain/entities/media_metadata.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/l10n/app_localizations.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/core/utils/web_url_helper.dart';
import 'package:popular_movies/core/widgets/details/media_details_error_view.dart';
import 'package:popular_movies/core/widgets/details/media_details_scaffold.dart';
import 'package:popular_movies/core/widgets/details/media_details_shimmer.dart';

class _TestBoolCubit extends Cubit<bool> {
  _TestBoolCubit() : super(false);

  void emitValue(bool value) => emit(value);
}

void main() {
  group('WebUrlHelper', () {
    test('accepts valid http/https URLs and scheme-less domains', () {
      expect(
        WebUrlHelper.parseValidWebUri('https://example.com/show')?.toString(),
        'https://example.com/show',
      );
      expect(
        WebUrlHelper.parseValidWebUri('http://example.com')?.toString(),
        'http://example.com',
      );
      expect(
        WebUrlHelper.parseValidWebUri('www.example.com/path')?.toString(),
        'https://www.example.com/path',
      );
    });

    test('rejects invalid placeholders and non-http schemes', () {
      expect(WebUrlHelper.parseValidWebUri(null), isNull);
      expect(WebUrlHelper.parseValidWebUri('   '), isNull);
      expect(WebUrlHelper.parseValidWebUri('none'), isNull);
      expect(WebUrlHelper.parseValidWebUri('N/A'), isNull);
      expect(WebUrlHelper.parseValidWebUri('javascript:123'), isNull);
      expect(WebUrlHelper.parseValidWebUri('mailto:a@b.com'), isNull);
      expect(WebUrlHelper.parseValidWebUri('.example.com'), isNull);
      expect(WebUrlHelper.parseValidWebUri('example.com.'), isNull);
    });

    test('falls back to TMDB URL when homepage is invalid and mediaId > 0', () {
      expect(
        WebUrlHelper.resolveMediaWebUri(
          homepage: 'none',
          mediaId: 42,
          fallbackPrefix: 'https://www.themoviedb.org/movie/',
        )?.toString(),
        'https://www.themoviedb.org/movie/42',
      );
      expect(
        WebUrlHelper.resolveMediaWebUri(
          homepage: 'none',
          mediaId: 0,
          fallbackPrefix: 'https://www.themoviedb.org/movie/',
        ),
        isNull,
      );
    });
  });

  group('CompactNumberFormatter', () {
    test('guards NaN, infinity, and negative counts safely', () {
      expect(CompactNumberFormatter.formatRating(double.nan), '0.0');
      expect(CompactNumberFormatter.formatRating(double.infinity), '0.0');
      expect(CompactNumberFormatter.format(-5), '0');
    });
  });

  group('SpokenLanguage.displayLabel', () {
    test(
      'trims whitespace-only englishName and falls back to trimmed name',
      () {
        const lang = SpokenLanguage(
          englishName: '   ',
          iso6391: 'ar',
          name: '  Arabic  ',
        );
        expect(lang.displayLabel, 'Arabic');
      },
    );
  });

  group('MediaDetailsErrorView', () {
    testWidgets(
      'falls back to defaultErrorMessage when errorMessage is blank',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.lightTheme(),
            home: const Scaffold(
              body: MediaDetailsErrorView(
                errorMessage: '   ',
                defaultErrorMessage: 'Default error copy',
              ),
            ),
          ),
        );

        expect(find.text('Default error copy'), findsOneWidget);
      },
    );
  });

  group('MediaDetailsShimmer', () {
    testWidgets('renders cleanly at width 300 without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.lightTheme(),
            home: const Scaffold(
              body: SizedBox(
                width: 300,
                child: MediaDetailsShimmer(
                  includeSeasonsPlaceholder: true,
                  includeSecondaryActionPlaceholder: true,
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('waitForDetailsRefresh', () {
    test('waits for isInProgress before completing on isDone', () async {
      final cubit = _TestBoolCubit();
      addTearDown(cubit.close);

      var completed = false;
      final future = waitForDetailsRefresh<bool>(
        cubit,
        isInProgress: (isRefreshing) => isRefreshing,
        isDone: (isRefreshing) => !isRefreshing,
        trigger: () {
          // Unrelated emission while not yet refreshing must not complete.
          cubit.emitValue(false);
        },
      ).then((_) => completed = true);

      await Future<void>.delayed(Duration.zero);
      expect(completed, isFalse);

      cubit.emitValue(true);
      await Future<void>.delayed(Duration.zero);
      expect(completed, isFalse);

      cubit.emitValue(false);
      await future;
      expect(completed, isTrue);
    });
  });
}
