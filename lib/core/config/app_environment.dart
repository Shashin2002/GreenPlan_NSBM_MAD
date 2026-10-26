import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

enum AppEnvironment { production, dev, staging }

class EnvironmentConfig {
  const EnvironmentConfig({
    required this.environment,
    required this.displayName,
    required this.androidApplicationId,
    required this.firebase,
    this.apiBaseUrl,
  });

  final AppEnvironment environment;
  final String displayName;
  final String androidApplicationId;
  final FirebaseEnvironmentConfig firebase;
  final String? apiBaseUrl;

  bool get isNonProduction => environment != AppEnvironment.production;

  void validate() {
    if (displayName.trim().isEmpty || androidApplicationId.trim().isEmpty) {
      throw StateError('Environment identity is incomplete.');
    }
    firebase.validate(environment);
    if (apiBaseUrl case final url? when url.trim().isNotEmpty) {
      final uri = Uri.tryParse(url);
      if (uri == null ||
          !uri.hasScheme ||
          !uri.isAbsolute ||
          uri.scheme != 'https') {
        throw StateError('API base URL must be an absolute HTTPS URL.');
      }
      if (isNonProduction &&
          RegExp(r'(^|[.-])(prod|production)([.-]|$)', caseSensitive: false)
              .hasMatch(uri.host)) {
        throw StateError(
          'A non-production build cannot use a production API URL.',
        );
      }
    }
  }
}

class FirebaseEnvironmentConfig {
  const FirebaseEnvironmentConfig({
    required this.apiKey,
    required this.appId,
    required this.messagingSenderId,
    required this.projectId,
    required this.storageBucket,
  });

  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;
  final String storageBucket;

  FirebaseOptions get options => FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: messagingSenderId,
        projectId: projectId,
        storageBucket: storageBucket,
      );

  void validate(AppEnvironment environment) {
    final values = [apiKey, appId, messagingSenderId, projectId, storageBucket];
    if (values.any((value) => value.trim().isEmpty)) {
      throw StateError(
        'Firebase configuration is missing for ${environment.name}. '
        'This build is not safe for backend-connected testing.',
      );
    }
    if (environment != AppEnvironment.production &&
        projectId == 'smart-gebere-d230e') {
      throw StateError(
        '${environment.name} must not use the existing smart-gebere-d230e project.',
      );
    }
  }
}
