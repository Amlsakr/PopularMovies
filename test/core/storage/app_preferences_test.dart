import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:popular_movies/core/resources/language_manager.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('ThemeMode defaults to system and persists round-trip', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final appPrefs = AppPreferences(prefs);

    expect(appPrefs.getThemeMode(), ThemeMode.system);

    await appPrefs.saveThemeMode(ThemeMode.dark);
    expect(appPrefs.getThemeMode(), ThemeMode.dark);

    await appPrefs.saveThemeMode(ThemeMode.light);
    expect(appPrefs.getThemeMode(), ThemeMode.light);
  });

  test('ThemeMode falls back to system on corrupted value', () async {
    SharedPreferences.setMockInitialValues({
      AppConstants.prefsKeyThemeMode: 'unknown_mode',
    });
    final prefs = await SharedPreferences.getInstance();
    final appPrefs = AppPreferences(prefs);

    expect(appPrefs.getThemeMode(), ThemeMode.system);
  });

  test('LanguageType round-trips and falls back on unknown code', () async {
    SharedPreferences.setMockInitialValues({
      AppConstants.prefsKeyLang: 'xx',
    });
    final prefs = await SharedPreferences.getInstance();
    final appPrefs = AppPreferences(prefs);

    expect(appPrefs.getLocale(), const Locale('en'));

    await appPrefs.changeAppLanguage(LanguageType.arabic);
    expect(appPrefs.getAppLanguage(), 'ar');
    expect(appPrefs.getLocale(), const Locale('ar'));
  });

  test('clearUserScopedData removes owner and scoped legacy favorite keys', () async {
    const owner = 'account_42';
    final movieKey = AppPreferences.scopedFavoritesKey(
      AppConstants.prefsKeyFavoriteMovieIds,
      owner,
    );
    final tvKey = AppPreferences.scopedFavoritesKey(
      AppConstants.prefsKeyFavoriteTvShowIds,
      owner,
    );
    SharedPreferences.setMockInitialValues({
      AppConstants.prefsKeyFavoritesOwner: owner,
      movieKey: ['10', '20'],
      tvKey: ['30'],
    });
    final prefs = await SharedPreferences.getInstance();
    final appPrefs = AppPreferences(prefs);

    await appPrefs.clearUserScopedData();

    expect(appPrefs.favoritesOwner, AppConstants.favoritesOwnerGuest);
    expect(prefs.getStringList(movieKey), isNull);
    expect(prefs.getStringList(tvKey), isNull);
  });
}
