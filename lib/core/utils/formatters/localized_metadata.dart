import 'package:intl/intl.dart';
import 'package:popular_movies/core/domain/entities/media_metadata.dart';
import 'package:popular_movies/core/utils/formatters/string_helpers.dart';
import 'package:popular_movies/l10n/app_localizations.dart';

extension LocalizedMetadata on AppLocalizations {
  String integer(int value) => NumberFormat('0', localeName).format(value);
  String? yearLabel(String? value) {
    final parsed = int.tryParse(value ?? '');
    return parsed == null
        ? value
        : NumberFormat('0000', localeName).format(parsed);
  }

  String mediaLabel(String value) => switch (value.trim().toLowerCase()) {
    'released' => mediaReleased,
    'rumored' => mediaRumored,
    'planned' => mediaPlanned,
    'in production' => mediaInProduction,
    'post production' => mediaPostProduction,
    'canceled' => mediaCanceled,
    'returning series' => mediaReturningSeries,
    'ended' => mediaEnded,
    'pilot' => mediaPilot,
    'scripted' => mediaScripted,
    'reality' => mediaReality,
    'documentary' => mediaDocumentary,
    'news' => mediaNews,
    'talk show' => mediaTalk,
    'video' => mediaShowVideo,
    'miniseries' => mediaMiniseries,
    'special' => mediaSpecial,

    'cancelled' => mediaCanceled,
    'talk' => mediaTalk,
    'news show' => mediaNews,
    _ => value,
  };
  String spokenLanguageLabel(String code, String english, String native) =>
      switch (code.toLowerCase()) {
        'en' => spokenEn,
        'ar' => spokenAr,
        'fr' => spokenFr,
        'de' => spokenDe,
        'it' => spokenIt,
        'es' => spokenEs,
        'ko' => spokenKo,
        'ja' => spokenJa,
        'zh' => spokenZh,
        'hi' => spokenHi,
        'tr' => spokenTr,
        'pt' => spokenPt,
        'ru' => spokenRu,

        _ => localeName == 'ar' && native.trim().isNotEmpty ? native : english,
      };

  Iterable<String> _localizedSpokenLabels(
    Iterable<SpokenLanguage> spokenLanguages,
  ) => spokenLanguages.map(
    (lang) => spokenLanguageLabel(lang.iso6391, lang.displayLabel, lang.name),
  );

  String _localizedOriginalLanguage(String originalLanguage) =>
      originalLanguage.trim().isEmpty
      ? ''
      : spokenLanguageLabel(
          originalLanguage,
          originalLanguage.toUpperCase(),
          originalLanguage.toUpperCase(),
        );

  String resolvePrimarySpokenLanguage(
    Iterable<SpokenLanguage> spokenLanguages,
    String originalLanguage,
  ) => resolvePrimaryLanguageLabel(
    _localizedSpokenLabels(spokenLanguages),
    _localizedOriginalLanguage(originalLanguage),
    fallback: notAvailable,
  );

  String resolveJoinedSpokenLanguages(
    Iterable<SpokenLanguage> spokenLanguages,
    String originalLanguage,
  ) => resolveJoinedLanguageLabel(
    _localizedSpokenLabels(spokenLanguages),
    _localizedOriginalLanguage(originalLanguage),
  );
}
