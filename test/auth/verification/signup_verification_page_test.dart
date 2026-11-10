import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/auth/signup/account_created_page.dart';
import 'package:smart_gebere/auth/verification/signup_verification_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class FakeVerificationGateway implements SignupVerificationGateway {
  FakeVerificationGateway({this.verified = false, this.failSend = false});
  bool verified;
  bool failSend;
  int sent = 0;
  int signedOut = 0;

  @override
  Future<bool> reloadAndCheckEmailVerified() async => verified;

  @override
  Future<void> sendEmailVerification() async {
    sent++;
    if (failSend) throw StateError('offline');
  }

  @override
  Future<void> signOut() async => signedOut++;
}

void main() {
  Widget subject(FakeVerificationGateway gateway) => MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [AppLocalizations.delegate],
        home: SignupVerificationPage(
          email: 'farmer@example.com',
          phoneNumber: '+94771234567',
          gateway: gateway,
        ),
      );

  testWidgets('masks destinations and sends a real email verification request',
      (tester) async {
    final gateway = FakeVerificationGateway();
    await tester.pumpWidget(subject(gateway));

    expect(find.textContaining('f***@example.com'), findsOneWidget);
    expect(find.textContaining('+94••••567'), findsOneWidget);
    expect(find.text('Verify your account'), findsOneWidget);
    expect(find.byKey(const Key('email-verification-card')), findsOneWidget);
    expect(find.byKey(const Key('sms-verification-card')), findsOneWidget);
    await tester.tap(find.byKey(const Key('email-verification-card')));
    await tester.pump();

    expect(gateway.sent, 1);
    expect(find.text('I verified my email'), findsOneWidget);
  });

  testWidgets('does not accept navigation as email verification',
      (tester) async {
    final gateway = FakeVerificationGateway();
    await tester.pumpWidget(subject(gateway));
    await tester.tap(find.byKey(const Key('email-verification-card')));
    await tester.pump();
    await tester.tap(find.text('I verified my email'));
    await tester.pump();

    expect(gateway.signedOut, 0);
    expect(find.textContaining('not complete yet'), findsOneWidget);
  });

  testWidgets('shows success only after genuine verification completes',
      (tester) async {
    final gateway = FakeVerificationGateway(verified: true);
    await tester.pumpWidget(subject(gateway));

    await tester.tap(find.byKey(const Key('email-verification-card')));
    await tester.pump();
    await tester.tap(find.text('I verified my email'));
    await tester.pumpAndSettle();

    expect(find.byType(AccountCreatedPage), findsOneWidget);
    expect(gateway.signedOut, 0);
  });
}
