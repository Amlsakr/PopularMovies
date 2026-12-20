import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/storage/app_preference.dart';

@injectable
class ThemeCubit extends Cubit<ThemeMode> {
  final AppPreferences _appPreferences;
  ThemeCubit(this._appPreferences) : super(_appPreferences.getThemeMode());

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state == mode) return;
    emit(mode);
    await _appPreferences.saveThemeMode(mode);
  }

  void toggleTheme({Brightness? platformBrightness}) {
    if (state == ThemeMode.system && platformBrightness != null) {
      setThemeMode(
        platformBrightness == Brightness.dark
            ? ThemeMode.light
            : ThemeMode.dark,
      );
    } else {
      setThemeMode(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
    }
  }
}
