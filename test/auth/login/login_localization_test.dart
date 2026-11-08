import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_gebere/auth/login/login.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/app_settings.dart';

class _FakeLoginAuthGateway implements LoginAuthGateway {
  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}
}

class _FakeLoginEmailStore implements LoginEmailStore {
  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String email) async {}
}

void main() {
  for (final locale in <Locale>[
    const Locale('en'),
    const Locale('si', 'LK'),
    const Locale('ta'),
  ]) {
    testWidgets('login screen uses ${locale.toLanguageTag()} translations',
        (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => AppSettings(initialLocale: locale),
          child: MaterialApp(
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: LoginPage(
              authGateway: _FakeLoginAuthGateway(),
              emailStore: _FakeLoginEmailStore(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations(locale);
      expect(find.text(l10n.text('welcomeBack')), findsOneWidget);
      expect(find.text(l10n.text('emailAddress')), findsOneWidget);
      expect(find.text(l10n.text('password')), findsOneWidget);
      expect(find.text(l10n.text('rememberMe')), findsOneWidget);
      expect(find.text(l10n.text('forgotPassword')), findsOneWidget);
      expect(find.text(l10n.text('logIn')), findsOneWidget);
      expect(find.text(l10n.text('createAnAccount')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
