import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:popular_movies/core/utils/formatters/localized_metadata.dart';
import 'package:popular_movies/core/utils/formatters/compact_number_formatter.dart';
import 'package:popular_movies/l10n/app_localizations_ar.dart';

void main() {
  test(
    'English and Arabic have the same nonempty messages and placeholders',
    () {
      Map<String, dynamic> catalog(String code) =>
          jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
              as Map<String, dynamic>;
      final en = catalog('en');
      final ar = catalog('ar');
      expect(ar.keys, unorderedEquals(en.keys));
      for (final key in en.keys) {
        if (key.startsWith('@@')) continue;
        if (key.startsWith('@')) {
          expect(ar[key]['placeholders'], en[key]['placeholders'], reason: key);
        } else {
          expect(en[key], isNotEmpty, reason: key);
          expect(ar[key], isNotEmpty, reason: key);
        }
      }
    },
  );

  test('Arabic plurals, statuses, language names and unavailable counts', () {
    final ar = AppLocalizationsAr();
    expect(ar.resultsCount(2, ar.integer(2)), 'نتيجتان');
    expect(ar.resultsCount(3, ar.integer(3)), contains('نتائج'));
    expect(ar.mediaLabel('Returning Series'), 'مستمر');
    expect(ar.spokenLanguageLabel('en', 'English', 'English'), 'الإنجليزية');
    expect(
      CompactNumberFormatter.formatPositiveInt(0, locale: ar),
      ar.notAvailable,
    );
  });
}
