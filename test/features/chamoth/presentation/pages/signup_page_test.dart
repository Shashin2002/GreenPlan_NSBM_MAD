import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/auth/signup/registration_service.dart';
import 'package:smart_gebere/auth/signup/sign_up.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class FakeRegistrationService implements RegistrationService {
  FakeRegistrationService({this.completer, this.failOnce = false});

  final Completer<void>? completer;
  bool failOnce;
  final registrations = <({RegistrationProfile profile, String password})>[];

  @override
  Future<void> register({
    required RegistrationProfile profile,
    required String password,
  }) async {
    registrations.add((profile: profile, password: password));
    if (completer != null) await completer!.future;
    if (failOnce) {
      failOnce = false;
      throw StateError('profile write failed');
    }
  }
}

void main() {
  Widget buildSubject(FakeRegistrationService service) => MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [AppLocalizations.delegate],
        home: SignupPage(registrationService: service),
      );

  Future<void> selectCountry(WidgetTester tester, String country) async {
    await tester.tap(find.byKey(const Key('country-selector')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, country);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(country).last);
    await tester.pumpAndSettle();
  }

  Future<void> enterValidDetails(WidgetTester tester) async {
    await selectCountry(tester, 'Sri Lanka');
    const values = [
      '  Chamoth Peshan  ',
      '0771234567',
      'grower@example.com',
      'Strong#123',
      'Strong#123',
    ];
    for (var i = 0; i < values.length; i++) {
      final field = find.byType(TextFormField).at(i);
      await tester.ensureVisible(field);
      await tester.enterText(field, values[i]);
    }
  }

  Future<void> agreeToTerms(WidgetTester tester) async {
    final checkbox = find.byType(CheckboxListTile).first;
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pump();
  }

  Future<void> submit(WidgetTester tester) async {
    final button = find.text('Continue');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
  }

  testWidgets('validates required signup fields', (tester) async {
    final service = FakeRegistrationService();
    await tester.pumpWidget(buildSubject(service));

    await submit(tester);

    expect(find.text('Full name is required.'), findsOneWidget);
    expect(
      find.text('Select the country for your phone number'),
      findsOneWidget,
    );
    expect(find.text('Select a country first'), findsWidgets);
    expect(find.text('Email address is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
    expect(find.text('Please confirm your password.'), findsOneWidget);
    expect(service.registrations, isEmpty);
  });

  testWidgets('requires consent before registering', (tester) async {
    final service = FakeRegistrationService();
    await tester.pumpWidget(buildSubject(service));
    await enterValidDetails(tester);

    await submit(tester);

    expect(
      find.text('Please agree to the Terms of Service and Privacy Policy.'),
      findsOneWidget,
    );
    expect(service.registrations, isEmpty);
  });

  testWidgets('submits trimmed profile details and the password',
      (tester) async {
    final service = FakeRegistrationService();
    await tester.pumpWidget(buildSubject(service));
    await enterValidDetails(tester);
    await agreeToTerms(tester);

    await submit(tester);
    await tester.pumpAndSettle();

    expect(service.registrations, hasLength(1));
    final registration = service.registrations.single;
    expect(registration.profile.fullName, 'Chamoth Peshan');
    expect(registration.profile.phone, '+94771234567');
    expect(registration.profile.country, 'Sri Lanka');
    expect(registration.profile.email, 'grower@example.com');
    expect(registration.password, 'Strong#123');
  });

  testWidgets('shows Firebase registration errors', (tester) async {
    final completer = Completer<void>();
    final service = FakeRegistrationService(completer: completer);
    await tester.pumpWidget(buildSubject(service));
    await enterValidDetails(tester);
    await agreeToTerms(tester);

    await submit(tester);
    completer.completeError(
      FirebaseAuthException(code: 'email-already-in-use'),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'An account already exists with this email. Please log in instead.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('allows retry after a profile initialization failure',
      (tester) async {
    final service = FakeRegistrationService(
      failOnce: true,
    );
    await tester.pumpWidget(buildSubject(service));
    await enterValidDetails(tester);
    await agreeToTerms(tester);

    await submit(tester);
    await tester.pumpAndSettle();

    expect(
      find.text('An unexpected error occurred. Please try again.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<ElevatedButton>(find.byType(ElevatedButton).first)
          .onPressed,
      isNotNull,
    );

    await submit(tester);
    await tester.pumpAndSettle();

    expect(service.registrations, hasLength(2));
  });

  testWidgets('prevents duplicate submissions while registration is pending',
      (tester) async {
    final completer = Completer<void>();
    final service = FakeRegistrationService(completer: completer);
    await tester.pumpWidget(buildSubject(service));
    await enterValidDetails(tester);
    await agreeToTerms(tester);

    await submit(tester);
    expect(service.registrations, hasLength(1));
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );

    completer.complete();
    await tester.pumpAndSettle();
  });
}
