import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import 'features/finance/finance_page.dart';
import 'features/finance/finance_store.dart';

/// Isolated sample data; production data and navigation are unchanged.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = FinanceStore('analytics-preview');
  await store.load();
  if (store.harvests.isEmpty && store.sales.isEmpty && store.buyers.isEmpty) {
    await store.seedDemo();
  }
  store.dispose();
  runApp(
    MaterialApp(
      supportedLocales: const [Locale('en'), Locale('si', 'LK'), Locale('ta')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) =>
          AppLocalizations.of(context).message('uiGreenPlanAnalyticsPreview'),
      theme: ThemeData(useMaterial3: true, fontFamily: 'Arial'),
      home: const FinancePage(owner: 'analytics-preview', dashboardOnly: true),
    ),
  );
}
