import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/auth/login/login.dart';
import 'package:smart_gebere/auth/signup/sign_up.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/onboarding/onboarding_page.dart';
import 'package:smart_gebere/settings/app_settings.dart';
import 'package:smart_gebere/splash/language_selection_page.dart';
import 'package:smart_gebere/splash/splash_screen.dart';

/// Records the route selected by a welcome button without building an
/// authentication page that depends on live Firebase services.
class _RecordingNavigatorObserver extends NavigatorObserver {
  Route<dynamic>? lastPushed;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    lastPushed = route;
    super.didPush(route, previousRoute);
  }
}

Widget _app(
  Widget subject, {
  AppSettings? settings,
  List<NavigatorObserver> observers = const <NavigatorObserver>[],
}) =>
    ChangeNotifierProvider(
      create: (_) => settings ?? AppSettings(),
      child: Consumer<AppSettings>(
        builder: (context, current, child) => MaterialApp(
          locale: current.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          navigatorObservers: observers,
          home: subject,
        ),
      ),
    );

Future<void> _tapWhenVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

void main() {
  late Directory hiveDirectory;

  setUpAll(() async {
    hiveDirectory = await Directory.systemTemp.createTemp('green_plan_splash_');
    Hive.init(hiveDirectory.path);
    await Hive.openBox<String>('user_prefs');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Hive.box<String>('user_prefs').clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await hiveDirectory.delete(recursive: true);
  });

  // Default SplashScreen is a routing loader, not the welcome screen.
  testWidgets('splash routes a first-time grower to onboarding',
      (tester) async {
    await tester.pumpWidget(
      _app(
        SplashScreen(
          readOnboardingComplete: () async => false,
          firstTimeBuilder: (_) => const OnboardingPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingPage), findsOneWidget);
  });

  testWidgets('splash routes a returning grower to its signed-out entry',
      (tester) async {
    await tester.pumpWidget(
      _app(
        SplashScreen(
          readOnboardingComplete: () async => true,
          returningUserBuilder: (_) => const Scaffold(body: Text('Login')),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('onboarding skip persists completion before language selection',
      (tester) async {
    var persisted = false;
    await tester.pumpWidget(
      _app(OnboardingPage(onCompleted: () async => persisted = true)),
    );
    await tester.pump();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(persisted, isTrue);
    expect(find.byType(LanguageSelectionPage), findsOneWidget);
  });

  testWidgets('language selection changes locale before continuing',
      (tester) async {
    final settings = AppSettings();
    await tester.pumpWidget(
      _app(
        LanguageSelectionPage(onContinue: () {}),
        settings: settings,
      ),
    );
    await tester.pump();
    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();
    expect(settings.locale, const Locale('ta'));
    expect(find.text('தொடரவும்'), findsOneWidget);
  });

  testWidgets('language selection works on a small viewport', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app(const LanguageSelectionPage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  // The optional welcome mode is kept separate from startup routing.
  testWidgets('optional welcome displays GreenPlan content and benefit cards',
      (tester) async {
    await tester.pumpWidget(_app(const SplashScreen(showWelcome: true)));
    await tester.pump();
    expect(find.byType(GreenPlanWelcomePage), findsOneWidget);
    expect(
      find.text('Plan, grow and harvest with confidence 🌱'),
      findsOneWidget,
    );
    expect(find.text('BOM & Layout'), findsOneWidget);
    expect(find.text('Disease Scan'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets('welcome runs supplied Get Started callback', (tester) async {
    var opened = false;
    await tester.pumpWidget(
      _app(SplashScreen(onGetStarted: () => opened = true)),
    );
    await _tapWhenVisible(tester, find.text('Get Started'));
    expect(opened, isTrue);
  });

  testWidgets('welcome runs supplied Log In callback', (tester) async {
    var opened = false;
    await tester.pumpWidget(
      _app(SplashScreen(onLogIn: () => opened = true)),
    );
    await _tapWhenVisible(tester, find.text('Log In'));
    expect(opened, isTrue);
  });

  testWidgets('welcome Get Started targets the existing signup screen',
      (tester) async {
    final observer = _RecordingNavigatorObserver();
    await tester.pumpWidget(
      _app(
        const SplashScreen(showWelcome: true),
        observers: [observer],
      ),
    );
    await _tapWhenVisible(tester, find.text('Get Started'));
    final route = observer.lastPushed;
    expect(route, isA<MaterialPageRoute<void>>());
    expect(
      (route! as MaterialPageRoute<void>)
          .builder(tester.element(find.byType(GreenPlanWelcomePage))),
      isA<SignupPage>(),
    );
  });

  testWidgets('welcome Log In targets the existing login screen',
      (tester) async {
    final observer = _RecordingNavigatorObserver();
    await tester.pumpWidget(
      _app(
        const SplashScreen(showWelcome: true),
        observers: [observer],
      ),
    );
    await _tapWhenVisible(tester, find.text('Log In'));
    final route = observer.lastPushed;
    expect(route, isA<MaterialPageRoute<void>>());
    expect(
      (route! as MaterialPageRoute<void>)
          .builder(tester.element(find.byType(GreenPlanWelcomePage))),
      isA<LoginPage>(),
    );
  });

  testWidgets('welcome Sinhala button changes locale and translations',
      (tester) async {
    final settings = AppSettings();
    await tester.pumpWidget(
      _app(const SplashScreen(showWelcome: true), settings: settings),
    );
    await _tapWhenVisible(tester, find.text('සිංහල'));
    await tester.pumpAndSettle();
    expect(settings.locale, const Locale('si', 'LK'));
    expect(find.text('ආරම්භ කරන්න'), findsOneWidget);
  });

  testWidgets('welcome Tamil button changes locale', (tester) async {
    final settings = AppSettings();
    await tester.pumpWidget(
      _app(const SplashScreen(showWelcome: true), settings: settings),
    );
    await _tapWhenVisible(tester, find.text('தமிழ்'));
    await tester.pumpAndSettle();
    expect(settings.locale, const Locale('ta'));
    expect(find.text('தொடங்குங்கள்'), findsOneWidget);
  });

  testWidgets('welcome does not overflow on supported viewport sizes',
      (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final size in [
      const Size(320, 568),
      const Size(360, 640),
      const Size(390, 844),
      const Size(800, 600),
      const Size(1024, 768),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(_app(const SplashScreen(showWelcome: true)));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'viewport: $size');
    }
  });
}
