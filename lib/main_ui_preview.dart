import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:smart_gebere/auth/signup/registration_service.dart';
import 'package:smart_gebere/auth/signup/sign_up.dart';
import 'package:smart_gebere/features/personal_profile/edit_personal_profile_page.dart';
import 'package:smart_gebere/features/personal_profile/personal_profile.dart';
import 'package:smart_gebere/features/personal_profile/profile_photo.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/l10n/fallback_localizations.dart';

/// Local-only UI preview. It intentionally does not initialize Firebase.
void main() => runApp(const GreenPlanUiPreviewApp());

class GreenPlanUiPreviewApp extends StatelessWidget {
  const GreenPlanUiPreviewApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        onGenerateTitle: (context) =>
            AppLocalizations.of(context).message('uiGreenPlanUIPreview'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          FallbackMaterialLocalizationsDelegate(),
          FallbackWidgetsLocalizationsDelegate(),
          FallbackCupertinoLocalizationsDelegate(),
        ],
        theme: ThemeData(colorSchemeSeed: const Color(0xFF2E7D32)),
        home: const _PreviewHome(),
      );
}

class _PreviewHome extends StatelessWidget {
  const _PreviewHome();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context).message('uiGreenPlanUIPreview'),
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppLocalizations.of(context).message(
                      'uiPreviewOnlyNoFirebaseFirestoreStorageOTPOrNetwork',
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    key: const Key('preview-signup'),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => SignupPage(
                          registrationService: _PreviewRegistrationService(),
                        ),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.of(context).message('uiPreviewSignup'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    key: const Key('preview-edit-profile'),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => EditPersonalProfilePage(
                          repository: _PreviewProfileGateway(),
                          photoGateway: _PreviewPhotoGateway(),
                          pickPhoto: _previewPhoto,
                        ),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.of(context)
                          .message('uiPreviewEditProfile'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

Future<ProfilePhotoSelection?> _previewPhoto() async => ProfilePhotoSelection(
      bytes: Uint8List.fromList(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGPQqzX6DwADlwHdzOZZJwAAAABJRU5ErkJggg==',
        ),
      ),
      contentType: 'image/png',
    );

class _PreviewRegistrationService implements RegistrationService {
  @override
  Future<void> register({
    required RegistrationProfile profile,
    required String password,
  }) async {}
}

class _PreviewProfileGateway implements PersonalProfileGateway {
  @override
  Stream<PersonalProfile?> watchCurrent() => Stream.value(
        const PersonalProfile(
          uid: 'preview-user',
          firstName: 'Preview',
          lastName: 'Farmer',
          email: 'preview@example.test',
          phone: '+94771234567',
          country: 'Sri Lanka',
        ),
      );

  @override
  Future<void> updateCurrent({
    required String firstName,
    required String lastName,
    required String phone,
    required String country,
  }) async {}
}

class _PreviewPhotoGateway implements ProfilePhotoGateway {
  @override
  Future<bool> removeCurrent({
    String? photoPath,
    CloudinaryProfileImage? profileImage,
  }) async =>
      true;

  @override
  Future<String> replaceCurrent({
    required ProfilePhotoSelection photo,
    String? previousPhotoPath,
  }) async =>
      'users/preview-user/profile/preview.png';
}
