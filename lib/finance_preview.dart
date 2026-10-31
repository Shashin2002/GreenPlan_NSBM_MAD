import 'package:flutter/material.dart';
import 'features/finance/finance_page.dart';

/// Standalone local ledger preview, independent of Firebase setup.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GreenPlan Finance',
      theme: ThemeData(useMaterial3: true, fontFamily: 'Arial'),
      home: const FinancePage(owner: 'finance-preview'),
    ),
  );
}
