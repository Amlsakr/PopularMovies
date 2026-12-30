import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/app/locale_cubit.dart';
import 'package:popular_movies/app/theme_cubit.dart';
import 'package:popular_movies/core/resources/language_manager.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:popular_movies/features/auth/presentation/widgets/account_profile_sheet.dart';
import 'package:popular_movies/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

class _MockLocaleCubit extends MockCubit<Locale> implements LocaleCubit {}

void main() {
  late _MockAuthCubit authCubit;
  late AppPreferences appPrefs;
  late ThemeCubit themeCubit;

  setUpAll(() {
    registerFallbackValue(LanguageType.english);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    appPrefs = AppPreferences(prefs);
    themeCubit = ThemeCubit(appPrefs);
    authCubit = _MockAuthCubit();
    when(() => authCubit.state).thenReturn(
      const AuthState(status: AuthStatus.guest),
    );
  });

  tearDown(() => themeCubit.close());

  testWidgets('toggling Dark and Light persists ThemeMode across cubit restart', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: authCubit),
          BlocProvider<ThemeCubit>.value(value: themeCubit),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, mode) => MaterialApp(
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: mode,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const Scaffold(body: AccountProfileSheet()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final darkOption = find.text('Dark');
    await tester.ensureVisible(darkOption);
    await tester.pumpAndSettle();
    await tester.tap(darkOption);
    await tester.pumpAndSettle();
    expect(themeCubit.state, ThemeMode.dark);
    expect(appPrefs.getThemeMode(), ThemeMode.dark);

    final restarted = ThemeCubit(appPrefs);
    addTearDown(restarted.close);
    expect(restarted.state, ThemeMode.dark);

    final lightOption = find.text('Light');
    await tester.ensureVisible(lightOption);
    await tester.pumpAndSettle();
    await tester.tap(lightOption);
    await tester.pumpAndSettle();
    expect(themeCubit.state, ThemeMode.light);
    expect(appPrefs.getThemeMode(), ThemeMode.light);
    expect(
      Theme.of(tester.element(find.byType(AccountProfileSheet))).brightness,
      Brightness.light,
    );
  });

  testWidgets('shows snackbar when LocaleCubit.setLocale returns false', (
    tester,
  ) async {
    final localeCubit = _MockLocaleCubit();
    when(() => localeCubit.state).thenReturn(const Locale('en'));
    when(
      () => localeCubit.setLocale(any()),
    ).thenAnswer((_) async => false);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: authCubit),
          BlocProvider<ThemeCubit>.value(value: themeCubit),
          BlocProvider<LocaleCubit>.value(value: localeCubit),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(body: AccountProfileSheet()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final arabicOption = find.text('العربية');
    await tester.ensureVisible(arabicOption);
    await tester.pumpAndSettle();
    await tester.tap(arabicOption);
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
  });
}
