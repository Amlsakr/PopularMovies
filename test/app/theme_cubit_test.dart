import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/app/theme_cubit.dart';
import 'package:popular_movies/core/storage/app_preference.dart';

class _MockAppPreferences extends Mock implements AppPreferences {}

void main() {
  late _MockAppPreferences appPreferences;

  setUpAll(() {
    registerFallbackValue(ThemeMode.system);
  });

  setUp(() {
    appPreferences = _MockAppPreferences();
    when(() => appPreferences.getThemeMode()).thenReturn(ThemeMode.system);
    when(() => appPreferences.saveThemeMode(any())).thenAnswer((_) async {});
  });

  test('initializes state from AppPreferences', () {
    when(() => appPreferences.getThemeMode()).thenReturn(ThemeMode.dark);
    final cubit = ThemeCubit(appPreferences);
    addTearDown(cubit.close);

    expect(cubit.state, ThemeMode.dark);
  });

  test('setThemeMode updates state and persists to AppPreferences', () async {
    final cubit = ThemeCubit(appPreferences);
    addTearDown(cubit.close);

    final ok = await cubit.setThemeMode(ThemeMode.dark);

    expect(ok, isTrue);
    expect(cubit.state, ThemeMode.dark);
    verify(() => appPreferences.saveThemeMode(ThemeMode.dark)).called(1);
  });

  test('setThemeMode is a no-op when mode is unchanged', () async {
    when(() => appPreferences.getThemeMode()).thenReturn(ThemeMode.light);
    final cubit = ThemeCubit(appPreferences);
    addTearDown(cubit.close);

    final ok = await cubit.setThemeMode(ThemeMode.light);

    expect(ok, isTrue);
    verifyNever(() => appPreferences.saveThemeMode(any()));
  });

  test('setThemeMode rolls back state when persistence throws', () async {
    when(() => appPreferences.getThemeMode()).thenReturn(ThemeMode.light);
    when(
      () => appPreferences.saveThemeMode(ThemeMode.dark),
    ).thenThrow(Exception('disk full'));
    final cubit = ThemeCubit(appPreferences);
    addTearDown(cubit.close);

    final ok = await cubit.setThemeMode(ThemeMode.dark);

    expect(ok, isFalse);
    expect(cubit.state, ThemeMode.light);
  });

  test('toggleTheme flips based on platformBrightness when system', () async {
    final cubit = ThemeCubit(appPreferences);
    addTearDown(cubit.close);

    cubit.toggleTheme(platformBrightness: Brightness.dark);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, ThemeMode.light);

    cubit.toggleTheme();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, ThemeMode.dark);

    cubit.toggleTheme();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, ThemeMode.light);
  });
}
