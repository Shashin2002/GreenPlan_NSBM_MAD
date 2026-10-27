import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/personal_profile/edit_personal_profile_page.dart';
import 'package:smart_gebere/features/personal_profile/personal_profile.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class FakeProfileGateway implements PersonalProfileGateway {
  FakeProfileGateway(this.profile, {this.fail = false});
  final PersonalProfile? profile;
  final bool fail;
  int updates = 0;
  @override
  Stream<PersonalProfile?> watchCurrent() => Stream.value(profile);
  @override
  Future<void> updateCurrent(
      {required String firstName,
      required String lastName,
      required String phone,
      required String country}) async {
    updates++;
    if (fail) throw StateError('offline');
  }
}

void main() {
  testWidgets('prefills and saves an existing personal profile',
      (tester) async {
    final fake = FakeProfileGateway(const PersonalProfile(
        uid: 'u',
        firstName: 'Ada',
        lastName: 'Lovelace',
        email: 'ada@example.com',
        phone: '0771234567',
        country: 'Sri Lanka'));
    await tester.pumpWidget(
        MaterialApp(
            localizationsDelegates: const [AppLocalizations.delegate],
            supportedLocales: AppLocalizations.supportedLocales,
            home: EditPersonalProfilePage(repository: fake)));
    await tester.pump();
    expect(find.text('ada@example.com'), findsOneWidget);
    await tester.tap(find.text('Save changes'));
    await tester.pump();
    expect(fake.updates, 1);
  });
  testWidgets('shows read-only legacy state for a missing document',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: EditPersonalProfilePage(repository: FakeProfileGateway(null))));
    await tester.pump();
    expect(find.textContaining('setup is required'), findsOneWidget);
  });

  testWidgets(
      'keeps the editor open and shows a retryable error on save failure',
      (tester) async {
    final fake = FakeProfileGateway(
      const PersonalProfile(
        uid: 'u',
        firstName: 'Ada',
        lastName: 'Lovelace',
        email: 'ada@example.com',
      ),
      fail: true,
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: EditPersonalProfilePage(repository: fake),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(fake.updates, 1);
    expect(find.textContaining('Could not save your profile'), findsOneWidget);
    expect(find.byType(EditPersonalProfilePage), findsOneWidget);
  });
}
