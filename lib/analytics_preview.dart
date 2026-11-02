import 'package:flutter/material.dart';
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
      debugShowCheckedModeBanner: false,
      title: 'GreenPlan Analytics Preview',
      theme: ThemeData(useMaterial3: true, fontFamily: 'Arial'),
      home: const FinancePage(owner: 'analytics-preview', dashboardOnly: true),
    ),
  );
}
