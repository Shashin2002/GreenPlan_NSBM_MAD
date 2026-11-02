import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/core/config/app_environment.dart';
import 'package:smart_gebere/core/config/environment_configs.dart';

FirebaseEnvironmentConfig firebase({String projectId = 'greenplan-dev'}) =>
    FirebaseEnvironmentConfig(
      apiKey: 'client-key',
      appId: '1:123:android:abc',
      messagingSenderId: '123',
      projectId: projectId,
      storageBucket: '$projectId.firebasestorage.app',
    );

void main() {
  test('development and staging identities are independently installable', () {
    expect(
      devEnvironmentConfig.androidApplicationId,
      'com.example.smart_gebere.dev',
    );
    expect(
      stagingEnvironmentConfig.androidApplicationId,
      'com.example.smart_gebere.staging',
    );
    expect(
      devEnvironmentConfig.androidApplicationId,
      isNot(stagingEnvironmentConfig.androidApplicationId),
    );
    expect(devEnvironmentConfig.displayName, 'GreenPlan Dev');
    expect(stagingEnvironmentConfig.displayName, 'GreenPlan Staging');
  });

  test('rejects missing Firebase configuration for non-production builds', () {
    expect(devEnvironmentConfig.validate, throwsA(isA<StateError>()));
  });

  test('rejects the existing Firebase project for development and staging', () {
    final config = EnvironmentConfig(
      environment: AppEnvironment.staging,
      displayName: 'GreenPlan Staging',
      androidApplicationId: 'com.example.smart_gebere.staging',
      firebase: firebase(projectId: 'smart-gebere-d230e'),
    );
    expect(config.validate, throwsA(isA<StateError>()));
  });

  test('rejects a production API endpoint for a development build', () {
    final config = EnvironmentConfig(
      environment: AppEnvironment.dev,
      displayName: 'GreenPlan Dev',
      androidApplicationId: 'com.example.smart_gebere.dev',
      firebase: firebase(),
      apiBaseUrl: 'https://api.production.example.test',
    );
    expect(config.validate, throwsA(isA<StateError>()));
  });

  test('accepts a complete isolated environment configuration', () {
    final config = EnvironmentConfig(
      environment: AppEnvironment.dev,
      displayName: 'GreenPlan Dev',
      androidApplicationId: 'com.example.smart_gebere.dev',
      firebase: firebase(),
      apiBaseUrl: 'https://api.dev.example.test',
    );
    expect(config.validate, returnsNormally);
  });
}
