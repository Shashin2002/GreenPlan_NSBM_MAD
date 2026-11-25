import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/auth/login/forgot_password_page.dart';
import 'package:smart_gebere/auth/login/login.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/splash/splash_screen.dart';
import 'package:smart_gebere/stream/stream_provider.dart';

Widget buildSubject({
  required Future<void> Function(String) sendResetEmail,
  Locale locale = const Locale('en'),
  String? initialEmail,
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: ForgotPasswordPage(
      sendResetEmail: sendResetEmail,
      initialEmail: initialEmail,
    ),
  );
}

void main() {
  Widget buildRecoveryFlow(Stream<UserModel?> authState) => MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: AuthSessionGate(
          authState: authState,
          dashboardBuilder: (_) => const Scaffold(body: Text('Home')),
          signedOutBuilder: (_) => SplashScreen(
            readOnboardingComplete: () async => true,
            returningUserBuilder: (_) => LoginPage(
              authGateway: _RecoveryAuthGateway(),
              emailStore: _RecoveryEmailStore(),
            ),
          ),
        ),
      );

  testWidgets('renders the localized recovery form', (tester) async {
    for (final locale in [
      const Locale('en'),
      const Locale('si', 'LK'),
      const Locale('ta'),
    ]) {
      await tester.pumpWidget(
        buildSubject(sendResetEmail: (_) async {}, locale: locale),
      );
      final l10n = AppLocalizations(locale);
      expect(find.text(l10n.text('forgotPasswordHeading')), findsOneWidget);
      expect(find.text(l10n.text('sendResetLink')), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text('????'), findsNothing);
    }
  });

  testWidgets('validates empty and malformed email without sending',
      (tester) async {
    var requests = 0;
    await tester.pumpWidget(
      buildSubject(
        sendResetEmail: (_) async {
          requests++;
        },
      ),
    );

    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();
    expect(find.text('Email address is required.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'bad address');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(requests, 0);
  });

  testWidgets('trims email and shows privacy-conscious confirmation',
      (tester) async {
    final requests = <String>[];
    await tester.pumpWidget(
      buildSubject(
        sendResetEmail: (email) async {
          requests.add(email);
        },
      ),
    );
    await tester.enterText(find.byType(TextFormField), ' grower@example.com ');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();

    expect(requests, ['grower@example.com']);
    expect(find.text('Reset link sent!'), findsOneWidget);
    expect(find.text('gr•••@example.com'), findsOneWidget);
    expect(
      find.textContaining('If an account exists for this email address'),
      findsOneWidget,
    );
    expect(find.text('Resend available in 30s'), findsOneWidget);
  });

  testWidgets('prevents duplicate sends while the reset request is pending',
      (tester) async {
    final completer = Completer<void>();
    var requests = 0;
    await tester.pumpWidget(
      buildSubject(
        sendResetEmail: (_) {
          requests++;
          return completer.future;
        },
      ),
    );
    await tester.enterText(find.byType(TextFormField), 'grower@example.com');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();
    expect(find.text('Sending…'), findsOneWidget);

    await tester.tap(find.text('Sending…'));
    expect(requests, 1);
    completer.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CheckYourEmailPage), findsOneWidget);
  });

  testWidgets('resend observes a cooldown and can be retried', (tester) async {
    var requests = 0;
    await tester.pumpWidget(
      buildSubject(
        sendResetEmail: (_) async {
          requests++;
        },
      ),
    );
    await tester.enterText(find.byType(TextFormField), 'grower@example.com');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Resend available in 30s'));
    expect(requests, 1);
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Resend Reset Link'), findsOneWidget);
    await tester.tap(find.text('Resend Reset Link'));
    await tester.pumpAndSettle();
    expect(requests, 2);
    expect(
      find.text(
        'If an account exists for this email address, a reset email will be sent.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Back to Login returns to the previous route', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      ForgotPasswordPage(sendResetEmail: (_) async {}),
                ),
              ),
              child: const Text('Open Login'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('forgot-password-back')));
    await tester.pumpAndSettle();
    expect(find.text('Open Login'), findsOneWidget);
  });

  testWidgets(
    'reset confirmation returns to Login without restarting signed-out Splash',
    (tester) async {
      final authStates = StreamController<UserModel?>();
      addTearDown(authStates.close);
      await tester.pumpWidget(buildRecoveryFlow(authStates.stream));

      authStates.add(null);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
      expect(find.byType(LoginPage), findsOneWidget);

      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'grower@example.com');
      await tester.tap(find.text('Send Reset Link'));
      await tester.pumpAndSettle();
      expect(find.byType(CheckYourEmailPage), findsOneWidget);

      await tester.tap(find.text('Back to Login'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(AuthSessionGate, skipOffstage: false), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
    },
  );

  testWidgets('shows network and rate-limit errors without exposing auth data',
      (tester) async {
    var requestError = FirebaseAuthException(code: 'network-request-failed');
    await tester.pumpWidget(
      buildSubject(sendResetEmail: (_) async => throw requestError),
    );
    await tester.enterText(find.byType(TextFormField), 'grower@example.com');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Could not connect. Check your internet connection and try again.',
      ),
      findsOneWidget,
    );

    requestError = FirebaseAuthException(code: 'too-many-requests');
    await tester.ensureVisible(find.text('Send Reset Link'));
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();
    expect(
      find.text('Too many attempts. Please try again later.'),
      findsOneWidget,
    );
    expect(find.byType(CheckYourEmailPage), findsNothing);
  });
}

class _RecoveryAuthGateway implements LoginAuthGateway {
  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}
}

class _RecoveryEmailStore implements LoginEmailStore {
  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String email) async {}
}
