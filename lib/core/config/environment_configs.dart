import 'package:smart_gebere/core/config/app_environment.dart';
import 'package:smart_gebere/firebase_options.dart';

EnvironmentConfig productionEnvironmentConfig() => EnvironmentConfig(
      environment: AppEnvironment.production,
      displayName: 'GreenPlan',
      androidApplicationId: 'com.example.smart_gebere',
      firebase: FirebaseEnvironmentConfig(
        apiKey: DefaultFirebaseOptions.currentPlatform.apiKey,
        appId: DefaultFirebaseOptions.currentPlatform.appId,
        messagingSenderId:
            DefaultFirebaseOptions.currentPlatform.messagingSenderId,
        projectId: DefaultFirebaseOptions.currentPlatform.projectId,
        storageBucket:
            DefaultFirebaseOptions.currentPlatform.storageBucket ?? '',
      ),
    );

const devEnvironmentConfig = EnvironmentConfig(
  environment: AppEnvironment.dev,
  displayName: 'GreenPlan Dev',
  androidApplicationId: 'com.example.smart_gebere.dev',
  firebase: FirebaseEnvironmentConfig(
    apiKey: String.fromEnvironment('DEV_FIREBASE_API_KEY'),
    appId: String.fromEnvironment('DEV_FIREBASE_APP_ID'),
    messagingSenderId:
        String.fromEnvironment('DEV_FIREBASE_MESSAGING_SENDER_ID'),
    projectId: String.fromEnvironment('DEV_FIREBASE_PROJECT_ID'),
    storageBucket: String.fromEnvironment('DEV_FIREBASE_STORAGE_BUCKET'),
  ),
  apiBaseUrl: String.fromEnvironment('DEV_API_BASE_URL'),
);

const stagingEnvironmentConfig = EnvironmentConfig(
  environment: AppEnvironment.staging,
  displayName: 'GreenPlan Staging',
  androidApplicationId: 'com.example.smart_gebere.staging',
  firebase: FirebaseEnvironmentConfig(
    apiKey: String.fromEnvironment('STAGING_FIREBASE_API_KEY'),
    appId: String.fromEnvironment('STAGING_FIREBASE_APP_ID'),
    messagingSenderId:
        String.fromEnvironment('STAGING_FIREBASE_MESSAGING_SENDER_ID'),
    projectId: String.fromEnvironment('STAGING_FIREBASE_PROJECT_ID'),
    storageBucket: String.fromEnvironment('STAGING_FIREBASE_STORAGE_BUCKET'),
  ),
  apiBaseUrl: String.fromEnvironment('STAGING_API_BASE_URL'),
);
