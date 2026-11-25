import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_gebere/auth/login/login.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/onboarding/onboarding_page.dart';
import 'package:smart_gebere/settings/app_settings.dart';
import 'package:smart_gebere/splash/language_selection_page.dart';
import 'package:smart_gebere/splash/splash_screen.dart';
import 'package:smart_gebere/stream/stream_provider.dart';

class _FlowEmailStore implements LoginEmailStore {
  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String email) async {}
}

class _FlowAuthGateway implements LoginAuthGateway {
  _FlowAuthGateway(this.signedIn);

  final VoidCallback signedIn;

  @override
  Future<void> signIn({required String email, required String password}) async {
    signedIn();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {}
}

Widget _flowApp(StreamController<UserModel?> session) {
  final settings = AppSettings(initialLocale: const Locale('en'));
  final auth = _FlowAuthGateway(
    () => session.add(const UserModel(uid: 'flow-test-user')),
  );

  return ChangeNotifierProvider.value(
    value: settings,
    child: Consumer<AppSettings>(
      builder: (context, current, _) => MaterialApp(
        locale: current.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: AuthSessionGate(
          authState: session.stream,
          dashboardBuilder: (_) => const Scaffold(body: Text('Home screen')),
          signedOutBuilder: (_) => SplashScreen(
            firstTimeBuilder: (_) => OnboardingPage(
              onCompleted: () async {},
              loginBuilder: (context) => LanguageSelectionPage(
                onContinue: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => LoginPage(
                      authGateway: auth,
                      emailStore: _FlowEmailStore(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _startAtOnboarding(
  WidgetTester tester,
  StreamController<UserModel?> session,
) async {
  await tester.pumpWidget(_flowApp(session));
  session.add(null);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 900));
  await tester.pumpAndSettle();
  expect(
    find.byKey(const ValueKey('onboarding-current-page-0')),
    findsOneWidget,
  );
}

Future<void> _tapNext(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('onboarding-next')));
  await tester.pumpAndSettle();
}

Future<void> _continueFromLanguage(WidgetTester tester) async {
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
}

Future<void> _submitLogin(WidgetTester tester) async {
  await tester.enterText(
    find.byType(TextFormField).at(0),
    'grower@example.com',
  );
  await tester.enterText(find.byType(TextFormField).at(1), 'password123');
  await tester.tap(find.text('Log In'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'forward flow is Splash → three onboarding slides → Language → Login → Home',
    (tester) async {
      final session = StreamController<UserModel?>();
      addTearDown(session.close);

      await _startAtOnboarding(tester, session);
      await _tapNext(tester);
      expect(
        find.byKey(const ValueKey('onboarding-current-page-1')),
        findsOneWidget,
      );
      await _tapNext(tester);
      expect(
        find.byKey(const ValueKey('onboarding-current-page-2')),
        findsOneWidget,
      );
      await _tapNext(tester);
      expect(find.byType(LanguageSelectionPage), findsOneWidget);

      await _continueFromLanguage(tester);
      expect(find.byType(LoginPage), findsOneWidget);
      await _submitLogin(tester);
      expect(find.text('Home screen'), findsOneWidget);
    },
  );

  testWidgets('Back follows replacement semantics after onboarding completes',
      (tester) async {
    final session = StreamController<UserModel?>();
    addTearDown(session.close);

    await _startAtOnboarding(tester, session);
    await _tapNext(tester);
    await _tapNext(tester);
    await _tapNext(tester);
    expect(find.byType(LanguageSelectionPage), findsOneWidget);

    await _continueFromLanguage(tester);
    expect(find.byType(LoginPage), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(LanguageSelectionPage), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(OnboardingPage), findsNothing);
  });

  testWidgets('Skip opens Language Selection and Back returns to Splash',
      (tester) async {
    final session = StreamController<UserModel?>();
    addTearDown(session.close);

    await _startAtOnboarding(tester, session);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(LanguageSelectionPage), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(OnboardingPage), findsNothing);
  });

  testWidgets('onboarding content adapts to desktop and phone viewports',
      (tester) async {
    final session = StreamController<UserModel?>();
    addTearDown(session.close);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    await _startAtOnboarding(tester, session);
    expect(tester.getSize(find.byType(OnboardingPage)).width, 1440);
    expect(find.byType(Image), findsWidgets);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pump();
    expect(tester.getSize(find.byType(OnboardingPage)).width, 390);
    expect(find.byType(Image), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
