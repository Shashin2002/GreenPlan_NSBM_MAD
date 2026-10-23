import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:smart_gebere/core/config/firebase_client_options.dart';
import 'package:smart_gebere/core/services/connectivity_service.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/l10n/fallback_localizations.dart';
import 'package:smart_gebere/settings/app_settings.dart';
import 'package:smart_gebere/stream/stream_provider.dart';
import 'package:smart_gebere/utils/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final firebaseOptions =
      FirebaseClientOptions.fromEnvironment.forPlatform(defaultTargetPlatform);
  if (firebaseOptions == null) {
    runApp(
      FirebaseConfigurationRequiredApp(
        missingValues: FirebaseClientOptions.fromEnvironment
            .missingValuesFor(defaultTargetPlatform),
      ),
    );
    return;
  }

  try {
    await dotenv.load(fileName: '.env.example');
    await Firebase.initializeApp(options: firebaseOptions);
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
        child: const GreenPlanApp(),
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
  const GreenPlanApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return MaterialApp(
      title: 'GreenPlan',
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
      home: const StreamProviderClass(),
    );
  }
}

class FirebaseConfigurationRequiredApp extends StatelessWidget {
  const FirebaseConfigurationRequiredApp({
    required this.missingValues,
    super.key,
  });

  final List<String> missingValues;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GreenPlan setup required',
      theme: TAppTheme.lightTheme,
      home: _StartupMessagePage(
        title: 'Firebase setup required',
        message: 'Configure the team-approved Firebase project to continue.',
        details: missingValues.isEmpty
            ? 'Firebase is not configured for this platform.'
            : 'Missing configuration: ${missingValues.join(', ')}',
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
                  Text(
                    'GreenPlan',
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
