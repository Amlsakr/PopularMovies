import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/storage/app_preference.dart';

@injectable
class ThemeCubit extends Cubit<ThemeMode> {
  final AppPreferences _appPreferences;
  ThemeCubit(this._appPreferences) : super(_appPreferences.getThemeMode());

  Future<bool> setThemeMode(ThemeMode mode) async {
    if (state == mode) return true;
    final previous = state;
    emit(mode);
    try {
      await _appPreferences.saveThemeMode(mode);
      return true;
    } catch (_) {
      if (!isClosed) emit(previous);
      return false;
    }
  }

  void toggleTheme({Brightness? platformBrightness}) {
    if (state == ThemeMode.system && platformBrightness != null) {
      unawaited(
        setThemeMode(
          platformBrightness == Brightness.dark
              ? ThemeMode.light
              : ThemeMode.dark,
        ),
      );
    } else {
      unawaited(
        setThemeMode(
          state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
        ),
      );
    }
  }
}
