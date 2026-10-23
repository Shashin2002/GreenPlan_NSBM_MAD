import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/core/config/firebase_client_options.dart';

void main() {
  const config = FirebaseClientOptions(
    apiKey: 'api-key',
    messagingSenderId: 'sender-id',
    projectId: 'project-id',
    webAppId: 'web-app-id',
    androidAppId: 'android-app-id',
    iosAppId: 'ios-app-id',
    iosBundleId: 'com.example.greenplan',
  );

  test('requires a project-approved app id for the selected platform', () {
    expect(config.forPlatform(TargetPlatform.android)?.appId, 'android-app-id');
    expect(config.forPlatform(TargetPlatform.iOS)?.appId, 'ios-app-id');
    expect(
      config.forPlatform(TargetPlatform.android, isWeb: true)?.appId,
      'web-app-id',
    );
    expect(config.forPlatform(TargetPlatform.windows), isNull);
    expect(config.forPlatform(TargetPlatform.macOS), isNull);
    expect(
      config.missingValuesFor(TargetPlatform.macOS, isWeb: false),
      contains('Firebase configuration for macOS'),
    );
  });

  test('reports missing Firebase values instead of using a fallback project',
      () {
    const missing = FirebaseClientOptions(
      apiKey: '',
      messagingSenderId: '',
      projectId: '',
      webAppId: '',
      androidAppId: '',
      iosAppId: '',
    );

    expect(
      missing.missingValuesFor(TargetPlatform.android, isWeb: false),
      containsAll([
        'FIREBASE_API_KEY',
        'FIREBASE_MESSAGING_SENDER_ID',
        'FIREBASE_PROJECT_ID',
        'FIREBASE_ANDROID_APP_ID',
      ]),
    );
    expect(missing.forPlatform(TargetPlatform.android), isNull);
    expect(
      missing.missingValuesFor(TargetPlatform.android, isWeb: true),
      contains('FIREBASE_WEB_APP_ID'),
    );
  });
}
