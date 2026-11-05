import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_gebere/auth/login/login.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/settings_change_password_dialog.dart';

class _MockUser extends Mock implements User {}

class _MockUserInfo extends Mock implements UserInfo {}

class _FakeLoginAuthGateway implements LoginAuthGateway {
  _FakeLoginAuthGateway({this.request});

  final Future<void> Function(String email)? request;
  final resetEmails = <String>[];

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    resetEmails.add(email);
    await request?.call(email);
  }
}

Widget _buildSubject({
  required User? user,
  required _FakeLoginAuthGateway auth,
}) {
  return MaterialApp(
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => SettingsChangePasswordDialog(
                user: user,
                authGateway: auth,
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
}

User _emailPasswordUser({
  String email = 'verified@example.com',
  bool emailVerified = true,
  String providerId = 'password',
}) {
  final user = _MockUser();
  final provider = _MockUserInfo();
  when(() => user.email).thenReturn(email);
  when(() => user.emailVerified).thenReturn(emailVerified);
  when(() => user.providerData).thenReturn([provider]);
  when(() => provider.providerId).thenReturn(providerId);
  return user;
}

void main() {
  testWidgets('Cancel does not send and Send Email has high-contrast text',
      (tester) async {
    final auth = _FakeLoginAuthGateway();
    await tester.pumpWidget(
      _buildSubject(user: _emailPasswordUser(), auth: auth),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('verified@example.com'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Send Email'),
    );
    expect(
      button.style!.foregroundColor!.resolve({}),
      Colors.white,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(auth.resetEmails, isEmpty);
  });

  testWidgets('sends a reset request to the verified signed-in email',
      (tester) async {
    final auth = _FakeLoginAuthGateway();
    await tester.pumpWidget(
      _buildSubject(user: _emailPasswordUser(), auth: auth),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send Email'));
    await tester.pumpAndSettle();
    expect(auth.resetEmails, ['verified@example.com']);
    expect(
      find.text(
        'If an account exists for this email address, a reset email will be sent.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('blocks duplicate requests and unsupported providers',
      (tester) async {
    final completer = Completer<void>();
    final auth = _FakeLoginAuthGateway(request: (_) => completer.future);
    await tester.pumpWidget(
      _buildSubject(user: _emailPasswordUser(), auth: auth),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send Email'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(auth.resetEmails, ['verified@example.com']);
    completer.complete();
    await tester.pumpAndSettle();

    final unsupportedAuth = _FakeLoginAuthGateway();
    await tester.pumpWidget(
      _buildSubject(
        user: _emailPasswordUser(providerId: 'google.com'),
        auth: unsupportedAuth,
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This account uses a different sign-in provider. Manage its password with that provider.',
      ),
      findsOneWidget,
    );
    expect(find.text('Send Email'), findsNothing);
    expect(unsupportedAuth.resetEmails, isEmpty);
  });

  testWidgets('requires a verified email identity', (tester) async {
    final auth = _FakeLoginAuthGateway();
    await tester.pumpWidget(
      _buildSubject(
        user: _emailPasswordUser(emailVerified: false),
        auth: auth,
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Verify your email address before requesting a password reset.',
      ),
      findsOneWidget,
    );
    expect(find.text('Send Email'), findsNothing);
  });

  testWidgets('reports network errors without closing or signing out',
      (tester) async {
    final auth = _FakeLoginAuthGateway(
      request: (_) async {
        throw FirebaseAuthException(code: 'network-request-failed');
      },
    );
    await tester.pumpWidget(
      _buildSubject(user: _emailPasswordUser(), auth: auth),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send Email'));
    await tester.pumpAndSettle();

    expect(find.text('Change Password'), findsOneWidget);
    expect(
      find.text(
        'Could not connect. Check your internet connection and try again.',
      ),
      findsOneWidget,
    );
    expect(auth.resetEmails, ['verified@example.com']);
  });
}
