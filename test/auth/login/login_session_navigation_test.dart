import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenplan/auth/login/login.dart';
import 'package:greenplan/l10n/app_localizations.dart';
import 'package:greenplan/settings/app_settings.dart';
import 'package:greenplan/splash/splash_screen.dart';
import 'package:greenplan/stream/stream_provider.dart';
import 'package:provider/provider.dart';

class _SessionAuthGateway implements LoginAuthGateway {
  _SessionAuthGateway(this._onSignedIn);

  final VoidCallback _onSignedIn;

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> signIn({required String email, required String password}) async {
    _onSignedIn();
  }
}

class _SessionEmailStore implements LoginEmailStore {
  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String email) async {}
}

void main() {
  testWidgets('successful login returns to the auth gate and opens dashboard',
      (tester) async {
    final authStates = StreamController<UserModel?>();
    addTearDown(authStates.close);

    late final _SessionAuthGateway gateway;
    gateway = _SessionAuthGateway(
      () => authStates.add(const UserModel(uid: 'farmer-1')),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppSettings(initialLocale: const Locale('en')),
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: AuthSessionGate(
            authState: authStates.stream,
            dashboardBuilder: (_) => const Scaffold(body: Text('dashboard')),
            signedOutBuilder: (_) => SplashScreen(
              readOnboardingComplete: () async => true,
              returningUserBuilder: (_) => LoginPage(
                authGateway: gateway,
                emailStore: _SessionEmailStore(),
              ),
            ),
          ),
        ),
      ),
    );

    authStates.add(null);
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'grower@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'correct horse');
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    expect(find.text('dashboard'), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);
  });
}
