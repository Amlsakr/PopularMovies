import 'package:shared_preferences/shared_preferences.dart';
import 'package:popular_movies/core/utils/formatters/air_date_formatter.dart';
import 'package:popular_movies/core/utils/formatters/runtime_formatter.dart';
import 'package:popular_movies/core/resources/language_manager.dart';
import 'package:popular_movies/features/auth/domain/entities/tmdb_account.dart';
import 'package:popular_movies/core/storage/app_preference.dart';
import 'package:popular_movies/app/locale_cubit.dart';
import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:popular_movies/core/theme/app_theme.dart';
import 'package:popular_movies/l10n/app_localizations.dart';
import 'package:popular_movies/core/theme/string/app_string.dart';
import 'package:popular_movies/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:popular_movies/features/auth/presentation/welcome/welcome_screen.dart';
import 'package:popular_movies/features/auth/presentation/widgets/account_profile_sheet.dart';

class _MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

void main() {
  late _MockAuthCubit authCubit;

  setUp(() {
    authCubit = _MockAuthCubit();
    when(() => authCubit.signInWithTmdb()).thenAnswer((_) async {});
    when(() => authCubit.signUpWithTmdb()).thenAnswer((_) async {});
    when(() => authCubit.retryLastAction()).thenAnswer((_) async {});
    when(() => authCubit.refreshAccountIfNeeded()).thenAnswer((_) async {});
    when(() => authCubit.refreshAccountDetails()).thenAnswer((_) async {});
    when(() => authCubit.logout()).thenAnswer((_) async {});
    when(() => authCubit.continueAsGuest()).thenReturn(null);
    when(() => authCubit.cancelAuthorization()).thenReturn(null);
    when(() => authCubit.dismissSignUpPrompt()).thenReturn(null);
  });

  Widget buildSubject({AuthState state = const AuthState()}) {
    when(() => authCubit.state).thenReturn(state);
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.lightTheme(),
      home: BlocProvider<AuthCubit>.value(
        value: authCubit,
        child: const MediaQuery(
          data: MediaQueryData(size: Size(400, 900), disableAnimations: true),
          child: WelcomeScreen(),
        ),
      ),
    );
  }

  Future<LocaleCubit> openProfile(
    WidgetTester tester,
    AuthState state, {
    bool dark = false,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = AppPreferences(await SharedPreferences.getInstance());
    final cubit = LocaleCubit(prefs);
    addTearDown(cubit.close);
    when(() => authCubit.state).thenReturn(state);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: authCubit),
          BlocProvider<LocaleCubit>.value(value: cubit),
        ],
        child: BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) => MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: dark ? AppTheme.darkTheme() : AppTheme.lightTheme(),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => showAccountProfileSheet(context),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    return cubit;
  }

  testWidgets('guest sheet switches direction and persists language', (
    tester,
  ) async {
    final cubit = await openProfile(
      tester,
      const AuthState(status: AuthStatus.guest),
      dark: true,
    );
    expect(find.text('Browsing as Guest'), findsOneWidget);
    expect(find.text('Sign out'), findsNothing);
    await tester.ensureVisible(find.text('العربية'));
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(cubit.state, const Locale('ar'));
    final context = tester.element(find.byType(AccountProfileSheet));
    expect(Directionality.of(context), TextDirection.rtl);
    final ar = AppLocalizations.of(context)!;
    expect(find.text(ar.authBrowsingAsGuest), findsOneWidget);
    expect(RuntimeFormatter.format(107, locale: ar), contains('س'));
    expect(
      AirDateFormatter.formatRunRange(
        firstAirDate: '2021-03-03',
        inProduction: true,
        locale: ar,
      ),
      contains(ar.presentLabel),
    );
    final restored = LocaleCubit(
      AppPreferences(await SharedPreferences.getInstance()),
    );
    addTearDown(restored.close);
    expect(restored.state, const Locale('ar'));
    await cubit.setLocale(LanguageType.english);
    await tester.pumpAndSettle();
    expect(Directionality.of(context), TextDirection.ltr);
  });

  testWidgets(
    'missing account data hides invalid identifiers and confirms logout',
    (tester) async {
      await openProfile(
        tester,
        const AuthState(
          status: AuthStatus.authenticated,
          account: TmdbAccount(id: 0, username: '  ', name: '', avatarUrl: ''),
        ),
      );
      expect(find.text('User'), findsOneWidget);
      expect(find.text('#0'), findsNothing);
      expect(find.text('Username'), findsNothing);
      final signOut = find.text('Sign out');
      await tester.ensureVisible(signOut);
      await tester.tap(signOut);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => authCubit.logout());
      await tester.tap(signOut);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: find.byType(AlertDialog), matching: signOut),
      );
      await tester.pumpAndSettle();
      verify(() => authCubit.logout()).called(1);
    },
  );

  testWidgets('long account data fits a short screen with keyboard insets', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 480);
    addTearDown(tester.view.reset);
    final username = 'name' * 80;
    final account = TmdbAccount(
      id: 123456789,
      username: username,
      name: '👩🏽‍💻${'long' * 80}',
    );
    expect(account.initial, '👩🏽‍💻');
    await openProfile(
      tester,
      AuthState(status: AuthStatus.authenticated, account: account),
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 160);
    await tester.pumpAndSettle();
    expect(find.text('@$username'), findsOneWidget);
    await tester.ensureVisible(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.text('Sign out')).dy,
      lessThanOrEqualTo(320),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping Sign in, Sign up, and As Guest triggers cubit actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(state: const AuthState(status: AuthStatus.unauthenticated)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppString.signIn));
    await tester.pump();
    verify(() => authCubit.signInWithTmdb()).called(1);

    await tester.tap(find.text(AppString.signUp));
    await tester.pump();
    verify(() => authCubit.signUpWithTmdb()).called(1);

    await tester.tap(find.text(AppString.asGuest));
    await tester.pump();
    verify(() => authCubit.continueAsGuest()).called(1);
  });

  testWidgets('shows loading indicator and cancel during in-flight sign in', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(
        state: const AuthState(
          status: AuthStatus.authorizing,
          activeAction: AuthFlowAction.signIn,
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(AppString.cancel), findsOneWidget);

    await tester.tap(find.text(AppString.cancel));
    await tester.pump();
    verify(() => authCubit.cancelAuthorization()).called(1);
  });

  testWidgets('shows TMDB sign-up return prompt card and can dismiss it', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(
        state: const AuthState(
          status: AuthStatus.unauthenticated,
          showSignUpReturnPrompt: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppString.authSignUpPromptTitle), findsOneWidget);
    expect(find.text(AppString.authSignUpPromptBody), findsOneWidget);

    await tester.tap(find.byTooltip(AppString.dismiss));
    await tester.pump();
    verify(() => authCubit.dismissSignUpPrompt()).called(1);
  });

  testWidgets('shows pre-existing error SnackBar on mount with Retry action', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(
        state: const AuthState(
          status: AuthStatus.unauthenticated,
          errorMessage: AppString.noInternetConnection,
          errorNonce: 1,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppString.noInternetConnection), findsOneWidget);
    await tester.tap(find.text(AppString.retry));
    await tester.pump();
    verify(() => authCubit.retryLastAction()).called(1);
  });

  testWidgets('shows SnackBar when errorNonce increments', (tester) async {
    final controller = StreamController<AuthState>.broadcast();
    addTearDown(controller.close);

    when(
      () => authCubit.state,
    ).thenReturn(const AuthState(status: AuthStatus.unauthenticated));
    whenListen(authCubit, controller.stream);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.lightTheme(),
        home: BlocProvider<AuthCubit>.value(
          value: authCubit,
          child: const MediaQuery(
            data: MediaQueryData(size: Size(400, 900), disableAnimations: true),
            child: WelcomeScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    controller.add(
      const AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: AppString.authCancelled,
        errorNonce: 1,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppString.authCancelled), findsOneWidget);
  });

  testWidgets(
    'AccountProfileSheet shows account error with Retry and auto-closes on 401 session expiry',
    (tester) async {
      final controller = StreamController<AuthState>.broadcast();
      addTearDown(controller.close);

      whenListen(
        authCubit,
        controller.stream,
        initialState: const AuthState(
          status: AuthStatus.authenticated,
          accountErrorMessage: AppString.noInternetConnection,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme(),
          home: BlocProvider<AuthCubit>.value(
            value: authCubit,
            child: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => showAccountProfileSheet(context),
                  child: const Text('Open Profile'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Profile'));
      await tester.pumpAndSettle();

      expect(find.text(AppString.noInternetConnection), findsOneWidget);
      expect(find.text(AppString.retry), findsOneWidget);

      await tester.tap(find.text(AppString.retry));
      await tester.pump();
      verify(() => authCubit.refreshAccountDetails()).called(1);

      // Simulate 401 session expiry while sheet is open.
      controller.add(
        const AuthState(
          status: AuthStatus.unauthenticated,
          errorMessage: AppString.authSessionExpired,
          errorNonce: 1,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AccountProfileSheet), findsNothing);
      expect(find.text(AppString.authBrowsingAsGuest), findsNothing);
    },
  );
}
