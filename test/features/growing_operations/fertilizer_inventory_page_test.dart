import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_gebere/features/growing_operations/data/firestore_fertilizer_inventory_repository.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_inventory.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_inventory_page.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_purchase_history_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/utils/theme/popup_theme.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

void main() {
  late FakeFirebaseFirestore db;
  late _Auth auth;
  late _User user;
  late FirestoreFertilizerInventoryRepository repository;

  setUp(() {
    db = FakeFirebaseFirestore();
    auth = _Auth();
    user = _User();
    when(() => user.uid).thenReturn('alice');
    when(() => auth.currentUser).thenReturn(user);
    when(() => auth.authStateChanges()).thenAnswer((_) => const Stream.empty());
    repository = FirestoreFertilizerInventoryRepository(
      ownerUid: 'alice',
      firestore: db,
      auth: auth,
    );
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Future<String?> Function(BuildContext)? scanBarcode,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        theme: GreenPlanPopupTheme.apply(ThemeData()),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: FertilizerInventoryPage(
          repository: repository,
          scanBarcode: scanBarcode,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('empty inventory renders localized responsive controls',
      (tester) async {
    await pumpPage(tester);

    expect(find.text('Fertilizer inventory'), findsOneWidget);
    expect(find.text('Fertilizers & Supplies'), findsOneWidget);
    expect(find.text('Your inventory is empty'), findsOneWidget);
    expect(find.text('Add stock'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unknown barcode opens add item and retains leading zeroes',
      (tester) async {
    await pumpPage(tester, scanBarcode: (_) async => ' 0012345678905\r\n');
    await tester.tap(find.byTooltip('Scan barcode'));
    await tester.pumpAndSettle();
    final field = tester
        .widget<TextFormField>(find.byKey(const Key('inventory-item-barcode')));
    expect(field.controller!.text, '0012345678905');
    expect(find.text('Add inventory item'), findsOneWidget);
    expect(await repository.watchItems().first, isEmpty);
  });

  testWidgets('known barcode selects its exact item without changing stock',
      (tester) async {
    await repository.createItem(
      FertilizerInventoryItem(
        id: 'scan-item',
        name: 'Scanned NPK',
        description: '',
        category: FertilizerInventoryCategory.fertilizer,
        quantity: 0,
        maximumQuantity: 10,
        lowStockThreshold: 1,
        unit: FertilizerInventoryUnit.kg,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        barcode: '0012345678905',
      ),
      operationId: 'scan-create',
    );
    await pumpPage(tester, scanBarcode: (_) async => '0012345678905');
    await tester.tap(find.byTooltip('Scan barcode'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Scanned NPK'), findsWidgets);
    expect(find.widgetWithText(FilledButton, 'Restock'), findsOneWidget);
    expect((await repository.watchItems().first).single.quantity, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('manual scanner validates and returns the entered barcode',
      (tester) async {
    await pumpPage(tester);
    await tester.tap(find.byTooltip('Scan barcode'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use barcode'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid barcode up to 128 characters.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const Key('inventory-barcode-input')),
      '0012345678905',
    );
    await tester.tap(find.text('Use barcode'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('inventory-item-barcode')),
          )
          .controller!
          .text,
      '0012345678905',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancelled barcode scan leaves inventory unchanged',
      (tester) async {
    await pumpPage(tester, scanBarcode: (_) async => null);
    await tester.tap(find.byTooltip('Scan barcode'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(await repository.watchItems().first, isEmpty);
  });

  testWidgets('adds, restocks, deducts and opens persisted purchase history',
      (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('Add stock'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'NPK 20-20-20',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '5');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(3), '10');
    await tester.enterText(find.byType(TextFormField).at(4), '2');
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('NPK 20-20-20'), findsOneWidget);
    expect(find.text('5 / 10 kg'), findsOneWidget);
    expect(find.text('In stock'), findsOneWidget);

    await tester.ensureVisible(find.widgetWithText(TextButton, 'Restock'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Restock'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '3');
    await tester.tap(find.widgetWithText(FilledButton, 'Restock'));
    await tester.pumpAndSettle();
    expect(find.text('8 / 10 kg'), findsOneWidget);

    await tester.ensureVisible(find.text('Purchase history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Purchase history'));
    await tester.pumpAndSettle();
    expect(find.byType(FertilizerPurchaseHistoryPage), findsOneWidget);
    expect(find.text('NPK 20-20-20'), findsWidgets);
    expect(find.text('3 kg'), findsOneWidget);
    expect(find.text('LKR 0.00'), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(TextButton, 'Deduct'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Deduct'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '7');
    await tester.tap(find.widgetWithText(FilledButton, 'Deduct'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 10 kg'), findsOneWidget);
    expect(find.text('Low stock'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('out-of-stock state and delete confirmation retain history',
      (tester) async {
    final initialPurchase = FertilizerPurchase(
      id: 'initial-purchase',
      itemId: 'zero-stock',
      itemName: 'Out of stock item',
      quantity: 1,
      unit: FertilizerInventoryUnit.pcs,
      purchasedAt: DateTime.utc(2026, 11, 8),
      supplier: 'Garden shop',
      totalPriceLkr: 100,
      notes: '',
    );
    await repository.createItem(
      FertilizerInventoryItem(
        id: 'zero-stock',
        name: 'Out of stock item',
        description: '',
        category: FertilizerInventoryCategory.seeds,
        quantity: 1,
        maximumQuantity: 5,
        lowStockThreshold: 1,
        unit: FertilizerInventoryUnit.pcs,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
      operationId: initialPurchase.id,
      initialPurchase: initialPurchase,
    );
    await pumpPage(tester);

    expect(find.text('Out of stock item'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(TextButton, 'Deduct'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Deduct'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '1');
    await tester.tap(find.widgetWithText(FilledButton, 'Deduct'));
    await tester.pumpAndSettle();
    expect(find.text('Out of stock'), findsOneWidget);
    expect(find.byTooltip('Scan barcode'), findsOneWidget);
    await tester.ensureVisible(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Delete inventory item?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Your inventory is empty'), findsOneWidget);
    await tester.ensureVisible(find.text('Purchase history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Purchase history'));
    await tester.pumpAndSettle();
    expect(find.text('Out of stock item'), findsOneWidget);
    expect(find.text('1 pcs'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile width remains scrollable without layout exceptions',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpPage(tester);
    expect(find.text('Fertilizers & Supplies'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final locale in [
    const Locale('en'),
    const Locale('si', 'LK'),
    const Locale('ta'),
  ]) {
    testWidgets('inventory uses localized headings for ${locale.languageCode}',
        (tester) async {
      await pumpPage(tester, locale: locale);
      final localizations = AppLocalizations(locale);
      expect(
        find.text(localizations.text('fertilizerInventoryTitle')),
        findsOneWidget,
      );
      expect(
        find.text(localizations.text('fertilizerInventoryAddStock')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('signed-out account sees an authentication guard',
      (tester) async {
    when(() => auth.currentUser).thenReturn(null);
    repository = FirestoreFertilizerInventoryRepository(
      ownerUid: 'alice',
      firestore: db,
      auth: auth,
    );
    await pumpPage(tester);
    expect(
      find.text('Sign in with the account that owns this inventory.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
