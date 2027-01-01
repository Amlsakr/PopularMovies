import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/app/locale_cubit.dart';
import 'package:popular_movies/core/resources/language_manager.dart';
import 'package:popular_movies/core/storage/app_preference.dart';

class _MockAppPreferences extends Mock implements AppPreferences {}

void main() {
  late _MockAppPreferences appPreferences;

  setUpAll(() {
    registerFallbackValue(LanguageType.english);
  });

  setUp(() {
    appPreferences = _MockAppPreferences();
    when(() => appPreferences.getLocale()).thenReturn(const Locale('en'));
    when(() => appPreferences.changeAppLanguage(any())).thenAnswer((_) async {});
  });

  test('initializes locale from AppPreferences', () {
    when(() => appPreferences.getLocale()).thenReturn(const Locale('ar'));
    final cubit = LocaleCubit(appPreferences);
    addTearDown(cubit.close);

    expect(cubit.state, const Locale('ar'));
  });

  test('setLocale updates state and persists language', () async {
    final cubit = LocaleCubit(appPreferences);
    addTearDown(cubit.close);

    final ok = await cubit.setLocale(LanguageType.arabic);

    expect(ok, isTrue);
    expect(cubit.state, const Locale('ar'));
    verify(
      () => appPreferences.changeAppLanguage(LanguageType.arabic),
    ).called(1);
  });

  test('setLocale is a no-op when locale is unchanged', () async {
    final cubit = LocaleCubit(appPreferences);
    addTearDown(cubit.close);

    final ok = await cubit.setLocale(LanguageType.english);

    expect(ok, isTrue);
    verifyNever(() => appPreferences.changeAppLanguage(any()));
  });

  test('setLocale rolls back when persistence fails', () async {
    when(
      () => appPreferences.changeAppLanguage(LanguageType.arabic),
    ).thenAnswer((_) async => throw StateError('Language save failed'));
    final cubit = LocaleCubit(appPreferences);
    addTearDown(cubit.close);

    final ok = await cubit.setLocale(LanguageType.arabic);

    expect(ok, isFalse);
    expect(cubit.state, const Locale('en'));
  });

  test('toggleLanguage switches between English and Arabic', () async {
    final cubit = LocaleCubit(appPreferences);
    addTearDown(cubit.close);

    cubit.toggleLanguage();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, const Locale('ar'));

    cubit.toggleLanguage();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, const Locale('en'));
  });
}
