import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/onboarding/onboarding_page.dart';
import 'package:smart_gebere/settings/app_settings.dart';
import 'package:smart_gebere/splash/language_selection_page.dart';
import 'package:smart_gebere/splash/splash_screen.dart';

Widget _app(Widget subject, {AppSettings? settings}) => ChangeNotifierProvider(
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
          home: subject,
        ),
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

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

  testWidgets('language cards update the shared locale before continuing',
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

  testWidgets('entry screens remain usable on a small viewport',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app(const LanguageSelectionPage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
