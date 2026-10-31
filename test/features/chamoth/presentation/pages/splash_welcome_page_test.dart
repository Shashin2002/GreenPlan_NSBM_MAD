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
import 'package:smart_gebere/settings/app_settings.dart';
import 'package:smart_gebere/splash/splash_screen.dart';

void main() {
  late Directory hiveDirectory;

  setUpAll(() async {
    hiveDirectory = await Directory.systemTemp.createTemp('green_plan_splash_');
    Hive.init(hiveDirectory.path);
    await Hive.openBox<String>('user_prefs');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDownAll(() async {
    await Hive.close();
    await hiveDirectory.delete(recursive: true);
  });

  Widget buildSubject({
    VoidCallback? onGetStarted,
    VoidCallback? onLogIn,
    AppSettings? settings,
  }) {
    return ChangeNotifierProvider.value(
      value: settings ?? AppSettings(),
      child: MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: SplashScreen(
          onGetStarted: onGetStarted,
          onLogIn: onLogIn,
        ),
      ),
    );
  }

  Future<void> tapWhenVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
  }

  testWidgets('renders the GreenPlan welcome content and benefit cards',
      (tester) async {
    await tester.pumpWidget(buildSubject());

    expect(find.bySemanticsLabel('GreenPlan logo'), findsOneWidget);
    expect(
      find.text('Plan, grow and harvest with confidence \u{1F331}'),
      findsOneWidget,
    );
    expect(find.text('BOM & Layout'), findsOneWidget);
    expect(find.text('Disease Scan'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets('runs the supplied Get Started action', (tester) async {
    var opened = false;
    await tester.pumpWidget(buildSubject(onGetStarted: () => opened = true));

    await tapWhenVisible(tester, find.text('Get Started'));

    expect(opened, isTrue);
  });

  testWidgets('runs the supplied Log In action', (tester) async {
    var opened = false;
    await tester.pumpWidget(buildSubject(onLogIn: () => opened = true));

    await tapWhenVisible(tester, find.text('Log In'));

    expect(opened, isTrue);
  });

  testWidgets('opens the existing signup screen by default', (tester) async {
    await tester.pumpWidget(buildSubject());

    await tapWhenVisible(tester, find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.byType(SignupPage), findsOneWidget);
  });

  testWidgets('opens the existing login screen by default', (tester) async {
    await tester.pumpWidget(buildSubject());

    await tapWhenVisible(tester, find.text('Log In'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('selecting Sinhala updates the app locale and active styling',
      (tester) async {
    final settings = AppSettings();
    await tester.pumpWidget(buildSubject(settings: settings));

    expect(find.text('සිංහල'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Amharic'), findsNothing);
    expect(find.text('Afaan Oromo'), findsNothing);
    await tapWhenVisible(tester, find.text('සිංහල'));
    await tester.pumpAndSettle();

    expect(settings.locale, const Locale('si', 'LK'));
    final pill = tester.widget<Container>(find
        .ancestor(
          of: find.text('සිංහල'),
          matching: find.byType(Container),
        )
        .first);
    expect((pill.decoration! as BoxDecoration).color, const Color(0xFF1F5D3B));
  });

  testWidgets('English welcome button selects the English locale',
      (tester) async {
    final settings = AppSettings(initialLocale: const Locale('si', 'LK'));
    await tester.pumpWidget(buildSubject(settings: settings));

    await tapWhenVisible(tester, find.text('English'));
    await tester.pumpAndSettle();

    expect(settings.locale, const Locale('en'));
  });

  testWidgets('does not overflow across supported viewport sizes',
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
      await tester.pumpWidget(buildSubject());
      expect(tester.takeException(), isNull, reason: 'viewport: $size');
    }
  });
}
