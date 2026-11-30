import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenplan/auth/login/login.dart';
import 'package:greenplan/l10n/app_localizations.dart';
import 'package:greenplan/onboarding/onboarding_page.dart';
import 'package:greenplan/settings/app_settings.dart';
import 'package:greenplan/splash/language_selection_page.dart';
import 'package:greenplan/splash/splash_screen.dart';
import 'package:provider/provider.dart';

class _EmptyLoginEmailStore implements LoginEmailStore {
  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String email) async {}
}

void main() {
  testWidgets('Login Back opens Language Selection, not Splash or Onboarding',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppSettings(initialLocale: const Locale('en')),
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [AppLocalizations.delegate],
          home: LoginPage(emailStore: _EmptyLoginEmailStore()),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.byType(LanguageSelectionPage), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);
    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.byType(SplashScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
