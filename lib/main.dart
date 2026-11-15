import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:smart_gebere/core/config/app_environment.dart';
import 'package:smart_gebere/core/config/environment_configs.dart';
import 'package:smart_gebere/core/config/service_environment.dart';
import 'package:smart_gebere/core/services/connectivity_service.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/l10n/fallback_localizations.dart';
import 'package:smart_gebere/settings/app_settings.dart';
import 'package:smart_gebere/stream/stream_provider.dart';
import 'package:smart_gebere/utils/theme/app_theme.dart';

Future<void> main() async {
  await initializeGreenPlan(productionEnvironmentConfig());
}

Future<void> initializeGreenPlan(EnvironmentConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (!kIsWeb && defaultTargetPlatform != TargetPlatform.android) {
      runApp(
        UnsupportedFirebasePlatformApp(platform: defaultTargetPlatform),
      );
      return;
    }

    config.validate();
    final firebaseOptions = config.firebase.options;
    await dotenv.load(
      // Load the local environment file on every platform by default.
      // ignore: avoid_redundant_argument_values
      fileName: '.env',
      mergeWith: Map<String, String>.fromEntries(
        const <String, String>{
          'GEMINI_API_KEY': String.fromEnvironment('GEMINI_API_KEY'),
          'API_KEY': String.fromEnvironment('API_KEY'),
          'GOOGLE_API_KEY': String.fromEnvironment('GOOGLE_API_KEY'),
          'GEMINI_MODEL': String.fromEnvironment('GEMINI_MODEL'),
          'OPENWEATHER_API_KEY': String.fromEnvironment('OPENWEATHER_API_KEY'),
          'apiKeyW': String.fromEnvironment('apiKeyW'),
        }.entries.where((entry) => entry.value.trim().isNotEmpty),
      ),
    );
    dotenv.env.addAll(serviceEnvironment(dotenv.env));
    final firebaseApp = Firebase.apps.isEmpty
        ? await Firebase.initializeApp(options: firebaseOptions)
        : Firebase.app();
    if (firebaseApp.options.projectId != firebaseOptions.projectId ||
        firebaseApp.options.appId != firebaseOptions.appId) {
      throw StateError(
        'An existing Firebase app does not match the configured project.',
      );
    }
    await OfflineStorage.init();

    final appSettings = await AppSettings.load();
    final connectivityService = ConnectivityService();
    await connectivityService.init();

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: appSettings),
          ChangeNotifierProvider.value(value: connectivityService),
        ],
        child: GreenPlanApp(config: config),
      ),
    );
  } on Object catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        context: ErrorDescription('while initializing GreenPlan'),
      ),
    );
    runApp(const StartupFailureApp());
  }
}

class GreenPlanApp extends StatelessWidget {
  const GreenPlanApp({required this.config, super.key});

  final EnvironmentConfig config;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return MaterialApp(
      title: config.displayName,
      debugShowCheckedModeBanner: false,
      theme: TAppTheme.lightTheme,
      locale: settings.locale,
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
      home: config.isNonProduction
          ? Banner(
              message: config.environment.name.toUpperCase(),
              location: BannerLocation.topEnd,
              child: const StreamProviderClass(),
            )
          : const StreamProviderClass(),
    );
  }
}

class UnsupportedFirebasePlatformApp extends StatelessWidget {
  const UnsupportedFirebasePlatformApp({
    required this.platform,
    super.key,
  });

  final TargetPlatform platform;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GreenPlan platform not configured',
      theme: TAppTheme.lightTheme,
      home: _StartupMessagePage(
        title: 'Platform not configured',
        message:
            'Firebase startup is currently configured for Android and Web.',
        details: 'Firebase options are not configured for ${platform.name}. '
            'Add this platform with FlutterFire before running GreenPlan.',
      ),
    );
  }
}

class StartupFailureApp extends StatelessWidget {
  const StartupFailureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GreenPlan startup error',
      theme: TAppTheme.lightTheme,
      home: const _StartupMessagePage(
        title: 'GreenPlan could not start',
        message:
            'Application initialization failed. Check the approved Firebase '
            'configuration and local device setup.',
        details: 'See the Flutter startup error log for details.',
      ),
    );
  }
}

class _StartupMessagePage extends StatelessWidget {
  const _StartupMessagePage({
    required this.title,
    required this.message,
    required this.details,
  });

  final String title;
  final String message;
  final String details;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context).inlineText('GreenPlan'),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 24),
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Text(message),
                  const SizedBox(height: 12),
                  SelectableText(details),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
