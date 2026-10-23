import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseClientOptions {
  const FirebaseClientOptions({
    required this.apiKey,
    required this.messagingSenderId,
    required this.projectId,
    required this.webAppId,
    required this.androidAppId,
    required this.iosAppId,
    this.authDomain = '',
    this.storageBucket = '',
    this.iosBundleId = '',
  });

  static const fromEnvironment = FirebaseClientOptions(
    apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
    messagingSenderId: String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
    webAppId: String.fromEnvironment('FIREBASE_WEB_APP_ID'),
    androidAppId: String.fromEnvironment('FIREBASE_ANDROID_APP_ID'),
    iosAppId: String.fromEnvironment('FIREBASE_IOS_APP_ID'),
    authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
    storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
    iosBundleId: String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID'),
  );

  final String apiKey;
  final String messagingSenderId;
  final String projectId;
  final String webAppId;
  final String androidAppId;
  final String iosAppId;
  final String authDomain;
  final String storageBucket;
  final String iosBundleId;

  FirebaseOptions? forPlatform(
    TargetPlatform platform, {
    bool isWeb = kIsWeb,
  }) {
    if (apiKey.isEmpty || messagingSenderId.isEmpty || projectId.isEmpty) {
      return null;
    }

    final appId = isWeb
        ? webAppId
        : switch (platform) {
            TargetPlatform.android => androidAppId,
            TargetPlatform.iOS => iosAppId,
            TargetPlatform.macOS ||
            TargetPlatform.windows ||
            TargetPlatform.linux ||
            TargetPlatform.fuchsia =>
              '',
          };
    if (appId.isEmpty) return null;

    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      authDomain: !isWeb || authDomain.isEmpty ? null : authDomain,
      storageBucket: storageBucket.isEmpty ? null : storageBucket,
      iosBundleId: !isWeb && platform == TargetPlatform.iOS
          ? (iosBundleId.isEmpty ? null : iosBundleId)
          : null,
    );
  }

  List<String> missingValuesFor(
    TargetPlatform platform, {
    bool isWeb = kIsWeb,
  }) {
    final missing = <String>[];
    if (apiKey.isEmpty) missing.add('FIREBASE_API_KEY');
    if (messagingSenderId.isEmpty) {
      missing.add('FIREBASE_MESSAGING_SENDER_ID');
    }
    if (projectId.isEmpty) missing.add('FIREBASE_PROJECT_ID');

    if (isWeb) {
      if (webAppId.isEmpty) missing.add('FIREBASE_WEB_APP_ID');
    } else {
      final platformAppId = switch (platform) {
        TargetPlatform.android => androidAppId,
        TargetPlatform.iOS => iosAppId,
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux ||
        TargetPlatform.fuchsia =>
          null,
      };
      if (platformAppId == null) {
        missing.add('Firebase configuration for ${platform.name}');
      } else if (platformAppId.isEmpty) {
        missing.add(
          platform == TargetPlatform.android
              ? 'FIREBASE_ANDROID_APP_ID'
              : 'FIREBASE_IOS_APP_ID',
        );
      }
    }

    return missing;
  }
}
