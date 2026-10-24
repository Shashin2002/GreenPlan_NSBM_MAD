import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/auth/phone_verification/phone_verification.dart';
import 'package:smart_gebere/auth/phone_verification/verify_otp_page.dart';

class FakePhoneGateway implements PhoneVerificationGateway {
  int starts = 0;
  int verifies = 0;
  PhoneVerificationException? error;
  @override
  void cancel() {}
  @override
  Future<void> start(
      {required String phoneNumber,
      required void Function() onCodeSent,
      required void Function() onVerified}) async {
    starts++;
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
    await tester.pumpWidget(MaterialApp(
        home: VerifyOtpPage(
            phoneNumber: '0771234567',
            gateway: gateway,
            onVerified: () => verified = true)));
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
          'That code is not valid. Try again.');
    await tester.pumpWidget(MaterialApp(
        home: VerifyOtpPage(phoneNumber: '0771234567', gateway: gateway)));
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await tester.enterText(find.byType(TextField).at(i), '$i');
    }
    await tester.pump();
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.text('That code is not valid. Try again.'), findsOneWidget);
  });
}
