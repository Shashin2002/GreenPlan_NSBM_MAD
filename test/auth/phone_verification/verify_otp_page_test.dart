import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/auth/phone_verification/phone_verification.dart';
import 'package:smart_gebere/auth/phone_verification/verify_otp_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class FakePhoneGateway implements PhoneVerificationGateway {
  int starts = 0;
  int verifies = 0;
  PhoneVerificationException? error;
  PhoneVerificationException? startError;
  @override
  void cancel() {}
  @override
  Future<void> start({
    required String phoneNumber,
    required void Function() onCodeSent,
    required void Function() onVerified,
    required void Function(PhoneVerificationException error) onFailure,
  }) async {
    starts++;
    final failure = startError;
    if (failure != null) {
      onFailure(failure);
      return;
    }
    onCodeSent();
  }

  @override
  Future<void> verifyCode(String code) async {
    verifies++;
    if (error != null) throw error!;
  }
}

void main() {
  testWidgets('verifies only a complete code through the gateway',
      (tester) async {
    final gateway = FakePhoneGateway();
    var verified = false;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          AppLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: VerifyOtpPage(
          phoneNumber: '0771234567',
          gateway: gateway,
          onVerified: () => verified = true,
        ),
      ),
    );
    await tester.pump();
    expect(gateway.starts, 1);
    expect(find.text('Verify'), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tester.enterText(find.byType(TextField).at(i), '$i');
    }
    await tester.pump();
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(gateway.verifies, 1);
    expect(verified, isTrue);
  });

  testWidgets('shows Firebase validation errors without false success',
      (tester) async {
    final gateway = FakePhoneGateway()
      ..error = const PhoneVerificationException(
        PhoneVerificationFailure.invalidCode,
        'That code is not valid. Try again.',
      );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          AppLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: VerifyOtpPage(phoneNumber: '0771234567', gateway: gateway),
      ),
    );
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await tester.enterText(find.byType(TextField).at(i), '$i');
    }
    await tester.pump();
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.text('That code is not valid. Try again.'), findsOneWidget);
  });

  testWidgets('shows provider failures immediately without a false success',
      (tester) async {
    final gateway = FakePhoneGateway()
      ..startError = const PhoneVerificationException(
        PhoneVerificationFailure.network,
        'Check your connection and try again.',
      );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          AppLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: VerifyOtpPage(phoneNumber: '0771234567', gateway: gateway),
      ),
    );
    await tester.pump();
    expect(find.text('Check your connection and try again.'), findsOneWidget);
    expect(find.text('Verify'), findsOneWidget);
  });
}
