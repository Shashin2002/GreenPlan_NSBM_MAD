import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/features/finance/finance_forms.dart';
import 'package:smart_gebere/features/finance/finance_page.dart';
import 'package:smart_gebere/features/finance/finance_store.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('finance forms fit phone tablet and desktop screens',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = FinanceStore('sale-responsive');
    await store.load();
    await store.seedDemo();
    for (final size in [
      const Size(320, 568),
      const Size(427, 850),
      const Size(768, 1024),
      const Size(1440, 900),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: SaleForm(store: store, sale: store.sales.first),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Save sale'),
        350,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester.takeException(),
        isNull,
        reason: '${size.width}px sale form',
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: BuyerForm(store: store),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Save buyer'),
        350,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester.takeException(),
        isNull,
        reason: '${size.width}px buyer form',
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
  testWidgets(
      'Home finance destinations open the correct responsive screen and return',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = FinanceStore('local');
    await store.load();
    await store.seedDemo();
    for (final size in [
      const Size(1920, 1080),
      const Size(768, 1024),
      const Size(360, 800),
    ]) {
      tester.view.physicalSize = size;
      for (final income in [true, false]) {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => income
                          ? const IncomeTrackerPage()
                          : const CostAnalysisPage(),
                    ),
                  ),
                  child: const Text('Open Home shortcut'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open Home shortcut'));
        await tester.pumpAndSettle();
        expect(
          find.text(income ? 'Income Tracker' : 'Cost Analysis'),
          findsOneWidget,
        );
        expect(
          find.text(
            income ? 'All sales & earnings' : 'Estimate plan profitability',
          ),
          findsOneWidget,
        );
        expect(find.text('Designer'), findsNothing);
        final export = find.text(income ? 'Export report' : 'Export PDF Plan');
        await tester.scrollUntilVisible(
          export,
          400,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          tester.takeException(),
          isNull,
          reason: '${size.width}px ${income ? 'income' : 'costs'}',
        );

        await tester.scrollUntilVisible(
          find.byTooltip('Back'),
          -400,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(find.text('Open Home shortcut'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });
  testWidgets('dashboard fits the existing app at desktop and phone sizes',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final size in [
      const Size(1920, 1000),
      const Size(768, 1024),
      const Size(360, 800),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: const FinancePage(
              owner: 'responsive-test',
              embedded: true,
              dashboardOnly: true,
            ),
            bottomNavigationBar: SizedBox(
              height: 80,
              child: Row(
                children: [
                  for (final label in [
                    'Home',
                    'Crops',
                    'Add',
                    'Analytics',
                    'Profile',
                  ])
                    Expanded(child: Text(label)),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('TOTAL YIELD'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      if (size.width >= 900) {
        final first = tester.getTopLeft(find.text('TOTAL YIELD'));
        final last = tester.getTopLeft(find.text('LOSSES'));
        expect(last.dy, closeTo(first.dy, 1));
        expect(last.dx - first.dx, greaterThan(size.width / 2));
      }
      expect(tester.takeException(), isNull, reason: '${size.width}px');
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
  testWidgets('dashboard addition hides the separate finance navigation',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: FinancePage(owner: 'dashboard-test', dashboardOnly: true),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your farm performance'), findsOneWidget);
    expect(find.text('Income'), findsNothing);
    expect(find.text('Costs'), findsNothing);
    expect(find.text('Designer'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('dashboard and all period filters render at narrow mobile width',
      (tester) async {
    tester.view.physicalSize = const Size(340, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: FinancePage(owner: 'test'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your farm performance'), findsOneWidget);
    for (final filter in ['This month', 'Season', 'Year', 'This week']) {
      await tester.scrollUntilVisible(
        find.text(filter),
        -400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(filter));
      await tester.pumpAndSettle();
    }
  });
  testWidgets('buyer requires name and saves selected details', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = FinanceStore('test');
    await store.load();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: BuyerForm(store: store),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Save buyer'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save buyer'));
    await tester.pumpAndSettle();
    expect(store.buyers, isEmpty);
    await tester.scrollUntilVisible(
      find.byType(TextFormField).first,
      -500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextFormField).first, 'Kandy Market');
    await tester.scrollUntilVisible(
      find.text('Save buyer'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save buyer'));
    await tester.pumpAndSettle();
    expect(store.buyers.single['name'], 'Kandy Market');
    expect(tester.takeException(), isNull);
  });
  testWidgets('sale form recalculates and persists an edited pending sale',
      (tester) async {
    final store = FinanceStore('sale-test');
    await store.load();
    await store.seedDemo();
    final sale = store.sales.first;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: SaleForm(store: store, sale: sale),
      ),
    );
    await tester.ensureVisible(find.byType(TextFormField).first);
    await tester.enterText(find.byType(TextFormField).first, '9');
    await tester.pumpAndSettle();
    expect(find.text('Rs. 6,030'), findsOneWidget);
    await tester.ensureVisible(find.text('Pending'));
    await tester.tap(find.text('Pending'));
    await tester.ensureVisible(find.text('Save sale'));
    await tester.tap(find.text('Save sale'));
    await tester.pumpAndSettle();
    final saved = store.sales.firstWhere((s) => s['id'] == sale['id']);
    expect(saved['weight'], 9);
    expect(saved['status'], 'Pending');
    expect(FinanceStore.amount(saved), 6030);
    expect(tester.takeException(), isNull);
  });
}
