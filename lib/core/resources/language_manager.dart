import 'dart:ui';

enum LanguageType {
  english(code: 'en', locale: Locale('en')),
  arabic(code: 'ar', locale: Locale('ar'));

  final String code;
  final Locale locale;

  const LanguageType({required this.code, required this.locale});

  static LanguageType fromCode(String? code) {
    return LanguageType.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => LanguageType.english,
    );
  }
}
