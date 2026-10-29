import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/personal_profile/edit_personal_profile_page.dart';
import 'package:smart_gebere/features/personal_profile/personal_profile.dart';

class FakeProfileGateway implements PersonalProfileGateway {
  FakeProfileGateway(this.profile, {this.fail = false});
  final PersonalProfile? profile;
  final bool fail;
  int updates = 0;
  final saved =
      <({String firstName, String lastName, String phone, String country})>[];
  @override
  Stream<PersonalProfile?> watchCurrent() => Stream.value(profile);
  @override
  Future<void> updateCurrent({
    required String firstName,
    required String lastName,
    required String phone,
    required String country,
  }) async {
    updates++;
    saved.add(
      (
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        country: country,
      ),
    );
    if (fail) throw StateError('offline');
  }
}

void main() {
  testWidgets('prefills and saves an existing personal profile',
      (tester) async {
    final fake = FakeProfileGateway(
      const PersonalProfile(
        uid: 'u',
        firstName: 'Ada',
        lastName: 'Lovelace',
        email: 'ada@example.com',
        phone: '0771234567',
        country: 'Sri Lanka',
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: EditPersonalProfilePage(repository: fake)),
    );
    await tester.pump();
    expect(find.text('ada@example.com'), findsOneWidget);
    final save = find.text('Save Changes', skipOffstage: false);
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pump();
    expect(fake.updates, 1);
    expect(fake.saved.single.phone, '0771234567');
    expect(fake.saved.single.country, 'Sri Lanka');
  });

  testWidgets(
      'preserves an existing international phone during country-only update',
      (tester) async {
    final fake = FakeProfileGateway(
      const PersonalProfile(
        uid: 'u',
        firstName: 'Ada',
        lastName: 'Lovelace',
        email: 'ada@example.com',
        phone: '+94771234567',
        country: 'Sri Lanka',
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: EditPersonalProfilePage(repository: fake)),
    );
    await tester.pump();

    final countrySelector =
        find.byKey(const Key('profile-country-selector'), skipOffstage: false);
    await tester.ensureVisible(countrySelector);
    await tester.tap(countrySelector);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Ethiopia');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Ethiopia').last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'existing international number is preserved',
        skipOffstage: false,
      ),
      findsOneWidget,
    );

    final save = find.text('Save Changes', skipOffstage: false);
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pump();
    expect(fake.saved.single.country, 'Ethiopia');
    expect(fake.saved.single.phone, '+94771234567');
  });
  testWidgets('shows read-only legacy state for a missing document',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: EditPersonalProfilePage(repository: FakeProfileGateway(null)),
      ),
    );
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
        country: 'Sri Lanka',
      ),
      fail: true,
    );
    await tester.pumpWidget(
      MaterialApp(home: EditPersonalProfilePage(repository: fake)),
    );
    await tester.pump();

    final save = find.text('Save Changes', skipOffstage: false);
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(fake.updates, 1);
    expect(
      find.textContaining('Could not save your profile', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.byType(EditPersonalProfilePage), findsOneWidget);
  });

  testWidgets('presents an accessible, scrollable profile editor',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 520));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final fake = FakeProfileGateway(
      const PersonalProfile(
        uid: 'u',
        firstName: 'Ada',
        lastName: 'Lovelace',
        email: 'ada@example.com',
        phone: '0771234567',
        country: 'Sri Lanka',
        photoPath: 'users/u/profile/avatar.jpg',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: EditPersonalProfilePage(repository: fake)),
    );
    await tester.pump();

    expect(find.text('Profile photo'), findsOneWidget);
    expect(find.byKey(const Key('change-profile-photo')), findsOneWidget);
    expect(find.byKey(const Key('remove-profile-photo')), findsOneWidget);
    expect(find.text('First name'), findsOneWidget);
    expect(find.text('Last name'), findsOneWidget);
    expect(find.text('Email address'), findsAtLeastNWidgets(1));
    expect(find.byKey(const Key('profile-country-selector')), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Current profile photo for Ada Lovelace'),
      findsOneWidget,
    );

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('save-profile-changes')), findsOneWidget);
  });
}
