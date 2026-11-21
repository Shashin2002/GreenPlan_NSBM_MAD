import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/personal_profile/edit_personal_profile_page.dart';
import 'package:smart_gebere/features/personal_profile/personal_profile.dart';
import 'package:smart_gebere/features/personal_profile/profile_photo.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class FakeProfileGateway implements PersonalProfileGateway {
  FakeProfileGateway(
    this.profile, {
    this.fail = false,
    this.profileStream,
  });
  final PersonalProfile? profile;
  final bool fail;
  final Stream<PersonalProfile?>? profileStream;
  int updates = 0;
  final saved =
      <({String firstName, String lastName, String phone, String country})>[];
  @override
  Stream<PersonalProfile?> watchCurrent() =>
      profileStream ?? Stream.value(profile);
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

class FakePhotoGateway implements ProfilePhotoGateway {
  FakePhotoGateway({this.failure, this.completeReplacementImmediately = true});

  final Object? failure;
  final bool completeReplacementImmediately;
  int replacements = 0;
  int removals = 0;
  ProfilePhotoSelection? savedPhoto;
  String? previousPhotoPath;
  String? removedPhotoPath;
  CloudinaryProfileImage? removedCloudinaryImage;
  final replacementCompleter = Completer<String>();

  @override
  Future<String> replaceCurrent({
    required ProfilePhotoSelection photo,
    String? previousPhotoPath,
  }) {
    replacements++;
    savedPhoto = photo;
    this.previousPhotoPath = previousPhotoPath;
    if (failure != null) return Future<String>.error(failure!);
    if (completeReplacementImmediately) {
      return Future.value('users/u/profile/new.jpg');
    }
    return replacementCompleter.future;
  }

  @override
  Future<bool> removeCurrent({
    String? photoPath,
    CloudinaryProfileImage? profileImage,
  }) async {
    removals++;
    removedPhotoPath = photoPath;
    removedCloudinaryImage = profileImage;
    return true;
  }
}

const _png = <int>[
  0x89,
  0x50,
  0x4e,
  0x47,
  0x0d,
  0x0a,
  0x1a,
  0x0a,
  0x00,
  0x00,
  0x00,
  0x0d,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1f,
  0x15,
  0xc4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0d,
  0x49,
  0x44,
  0x41,
  0x54,
  0x08,
  0xd7,
  0x63,
  0xf8,
  0xcf,
  0xc0,
  0xf0,
  0x1f,
  0x00,
  0x05,
  0x00,
  0x01,
  0xff,
  0x89,
  0x99,
  0x3d,
  0x1d,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4e,
  0x44,
  0xae,
  0x42,
  0x60,
  0x82,
];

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
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: EditPersonalProfilePage(repository: fake),
      ),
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
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: EditPersonalProfilePage(repository: fake),
      ),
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
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: EditPersonalProfilePage(repository: FakeProfileGateway(null)),
      ),
    );
    await tester.pump();
    expect(find.textContaining('setup is required'), findsOneWidget);
  });

  testWidgets('shows a retry state when initial profile loading stalls',
      (tester) async {
    final controller = StreamController<PersonalProfile?>.broadcast();
    addTearDown(controller.close);
    const profile = PersonalProfile(
      uid: 'u',
      firstName: 'Ada',
      lastName: 'Lovelace',
      email: 'ada@example.com',
      country: 'Sri Lanka',
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: EditPersonalProfilePage(
          repository:
              FakeProfileGateway(null, profileStream: controller.stream),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 21));
    expect(
      find.textContaining('Could not load your profile'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('retry-profile-load')), findsOneWidget);

    await tester.tap(find.byKey(const Key('retry-profile-load')));
    await tester.pump();
    controller.add(profile);
    await tester.pump();
    expect(find.text('ada@example.com'), findsOneWidget);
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
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: EditPersonalProfilePage(repository: fake),
      ),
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
    final saveButton = tester
        .widget<ElevatedButton>(find.byKey(const Key('save-profile-changes')));
    expect(saveButton.onPressed, isNotNull);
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
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: EditPersonalProfilePage(repository: fake),
      ),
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

  testWidgets('selects a photo for preview then persists it on Save Changes',
      (tester) async {
    final profile = FakeProfileGateway(
      const PersonalProfile(
        uid: 'u',
        firstName: 'Ada',
        lastName: 'Lovelace',
        email: 'ada@example.com',
        country: 'Sri Lanka',
      ),
    );
    final photos = FakePhotoGateway();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: EditPersonalProfilePage(
          repository: profile,
          photoGateway: photos,
          pickPhoto: () async => ProfilePhotoSelection(
            bytes: Uint8List.fromList(_png),
            contentType: 'image/png',
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('change-profile-photo')));
    await tester.pumpAndSettle();
    expect(find.text('New photo selected'), findsOneWidget);

    final save =
        find.byKey(const Key('save-profile-changes'), skipOffstage: false);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(profile.updates, 1);
    expect(photos.replacements, 1);
    expect(photos.savedPhoto!.bytes, Uint8List.fromList(_png));
  });

  testWidgets('rejects invalid photo bytes without calling the photo gateway',
      (tester) async {
    final photos = FakePhotoGateway();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: EditPersonalProfilePage(
          repository: FakeProfileGateway(
            const PersonalProfile(
              uid: 'u',
              firstName: 'Ada',
              lastName: 'Lovelace',
              email: 'ada@example.com',
              country: 'Sri Lanka',
            ),
          ),
          photoGateway: photos,
          pickPhoto: () async => ProfilePhotoSelection(
            bytes: Uint8List.fromList([1, 2, 3]),
            contentType: 'image/png',
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('change-profile-photo')));
    await tester.pumpAndSettle();

    expect(find.textContaining('valid JPEG, PNG, or WebP'), findsOneWidget);
    expect(photos.replacements, 0);
    expect(
      tester
          .widget<ElevatedButton>(
            find.byKey(const Key('save-profile-changes')),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('keeps editor open and surfaces a photo upload failure',
      (tester) async {
    final photos = FakePhotoGateway(
      failure: const ProfilePhotoException('Upload permission was denied.'),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: EditPersonalProfilePage(
          repository: FakeProfileGateway(
            const PersonalProfile(
              uid: 'u',
              firstName: 'Ada',
              lastName: 'Lovelace',
              email: 'ada@example.com',
              country: 'Sri Lanka',
            ),
          ),
          photoGateway: photos,
          pickPhoto: () async => ProfilePhotoSelection(
            bytes: Uint8List.fromList(_png),
            contentType: 'image/png',
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('change-profile-photo')));
    await tester.pumpAndSettle();
    final save =
        find.byKey(const Key('save-profile-changes'), skipOffstage: false);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(
      find.text('Upload permission was denied.', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.byType(EditPersonalProfilePage), findsOneWidget);
  });

  testWidgets('removes a saved profile photo through the photo gateway',
      (tester) async {
    final photos = FakePhotoGateway();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: EditPersonalProfilePage(
          repository: FakeProfileGateway(
            const PersonalProfile(
              uid: 'u',
              firstName: 'Ada',
              lastName: 'Lovelace',
              email: 'ada@example.com',
              country: 'Sri Lanka',
              photoPath: 'users/u/profile/old.jpg',
            ),
          ),
          photoGateway: photos,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('remove-profile-photo')));
    final save =
        find.byKey(const Key('save-profile-changes'), skipOffstage: false);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(photos.removals, 1);
  });

  testWidgets('removes saved Cloudinary images and keeps legacy context',
      (tester) async {
    const image = CloudinaryProfileImage(
      secureUrl:
          'https://res.cloudinary.com/test-cloud/image/upload/profile/a.png',
      publicId: 'profile/a',
      assetId: 'asset-a',
      updatedAt: 1793350000000,
    );
    final photos = FakePhotoGateway();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: EditPersonalProfilePage(
          repository: FakeProfileGateway(
            const PersonalProfile(
              uid: 'u',
              firstName: 'Ada',
              lastName: 'Lovelace',
              email: 'ada@example.com',
              country: 'Sri Lanka',
              photoPath: 'users/u/profile/legacy.jpg',
              profileImage: image,
            ),
          ),
          photoGateway: photos,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('remove-profile-photo')));
    final save =
        find.byKey(const Key('save-profile-changes'), skipOffstage: false);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(photos.removals, 1);
    expect(photos.removedPhotoPath, 'users/u/profile/legacy.jpg');
    expect(photos.removedCloudinaryImage, image);
  });

  testWidgets(
      'ignores duplicate Save Changes taps while photo upload is active',
      (tester) async {
    final photos = FakePhotoGateway(completeReplacementImmediately: false);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: EditPersonalProfilePage(
          repository: FakeProfileGateway(
            const PersonalProfile(
              uid: 'u',
              firstName: 'Ada',
              lastName: 'Lovelace',
              email: 'ada@example.com',
              country: 'Sri Lanka',
            ),
          ),
          photoGateway: photos,
          pickPhoto: () async => ProfilePhotoSelection(
            bytes: Uint8List.fromList(_png),
            contentType: 'image/png',
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('change-profile-photo')));
    await tester.pumpAndSettle();
    final save =
        find.byKey(const Key('save-profile-changes'), skipOffstage: false);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.tap(save);
    await tester.pump();

    expect(photos.replacements, 1);
    photos.replacementCompleter.complete('users/u/profile/new.jpg');
    await tester.pumpAndSettle();
  });
}
