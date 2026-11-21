import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import 'features/finance/finance_page.dart';

/// Standalone local ledger preview, independent of Firebase setup.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
          AppLocalizations.of(context).message('uiGreenPlanFinance'),
      theme: ThemeData(useMaterial3: true, fontFamily: 'Arial'),
      home: const FinancePage(owner: 'finance-preview'),
    ),
  );
}
