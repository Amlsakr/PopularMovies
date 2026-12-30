import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:popular_movies/core/storage/app_preference.dart';

import '../core/resources/language_manager.dart';

@injectable
class LocaleCubit extends Cubit<Locale> {
  final AppPreferences _appPreferences;

  LocaleCubit(this._appPreferences) : super(_appPreferences.getLocale());

  int _revision = 0;
  Future<bool> setLocale(LanguageType type) async {
    if (state == type.locale) return true;
    final previous = state;
    final revision = ++_revision;
    // SharedPreferences updates its in-memory value immediately. Start the
    // write before notifying widgets that may issue localized requests.
    final save = _appPreferences.changeAppLanguage(type);
    emit(type.locale);
    try {
      await save;
      return true;
    } catch (_) {
      if (!isClosed && revision == _revision) {
        try {
          await _appPreferences.changeAppLanguage(
            LanguageType.fromCode(previous.languageCode),
          );
        } catch (_) {
          // The sheet reports the persistence failure to the user.
        }
        if (!isClosed && revision == _revision) emit(previous);
      }
      return false;
    }
  }

  void toggleLanguage() {
    final current = LanguageType.fromCode(state.languageCode);
    final next = current == LanguageType.english
        ? LanguageType.arabic
        : LanguageType.english;
    unawaited(setLocale(next));
  }
}
