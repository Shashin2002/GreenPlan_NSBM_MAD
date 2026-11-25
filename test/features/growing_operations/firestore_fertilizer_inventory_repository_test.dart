import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_gebere/features/growing_operations/data/firestore_fertilizer_inventory_repository.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_inventory.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

void main() {
  late FakeFirebaseFirestore db;
  late _Auth auth;
  late _User alice;
  late FirestoreFertilizerInventoryRepository repository;

  FertilizerInventoryItem item({
    String id = 'fertilizer-1',
    String? barcode,
    double quantity = 0,
  }) =>
      FertilizerInventoryItem(
        id: id,
        barcode: barcode,
        name: 'NPK 20-20-20',
        description: 'Balanced fertilizer',
        category: FertilizerInventoryCategory.fertilizer,
        quantity: quantity,
        maximumQuantity: 10,
        lowStockThreshold: 2,
        unit: FertilizerInventoryUnit.kg,
        createdAt: DateTime.utc(2026, 2, 2),
        updatedAt: DateTime.utc(2026, 2, 2),
      );

  FertilizerPurchase purchase({
    String id = 'purchase-1',
    String itemId = 'fertilizer-1',
    double quantity = 5,
  }) =>
      FertilizerPurchase(
        id: id,
        itemId: itemId,
        itemName: 'NPK 20-20-20',
        quantity: quantity,
        unit: FertilizerInventoryUnit.kg,
        purchasedAt: DateTime.utc(2026, 11, 8),
        supplier: 'Green Supplies',
        totalPriceLkr: 2500,
        notes: '',
      );

  test('barcodes round-trip without losing zeroes and cannot be reused',
      () async {
    await repository.createItem(
      item(barcode: '0012345678905'),
      operationId: 'barcode-create',
    );
    expect(
      (await repository.watchItems().first).single.barcode,
      '0012345678905',
    );
    await expectLater(
      repository.createItem(
        item(id: 'duplicate', barcode: '0012345678905'),
        operationId: 'barcode-duplicate',
      ),
      throwsA(isA<FertilizerBarcodeInUse>()),
    );
    await repository.updateItem(item(barcode: 'FERT-NPK-20'));
    expect((await repository.watchItems().first).single.barcode, 'FERT-NPK-20');
    await repository.updateItem(item());
    expect((await repository.watchItems().first).single.barcode, isNull);
  });

  test('barcode normalization trims scanner terminators and rejects bad input',
      () {
    expect(normalizeInventoryBarcode(' 00123\r\n'), '00123');
    for (final raw in ['', '   ', '12\u000034', 'A' * 129]) {
      expect(() => normalizeInventoryBarcode(raw), throwsFormatException);
    }
  });

  setUp(() {
    db = FakeFirebaseFirestore();
    auth = _Auth();
    alice = _User();
    when(() => alice.uid).thenReturn('alice');
    when(() => auth.currentUser).thenReturn(alice);
    repository = FirestoreFertilizerInventoryRepository(
      ownerUid: 'alice',
      firestore: db,
      auth: auth,
    );
  });

  test('stock status boundaries are calculated from saved quantities', () {
    expect(item().status, FertilizerStockStatus.out);
    expect(item(quantity: 2).status, FertilizerStockStatus.low);
    expect(item(quantity: 2.01).status, FertilizerStockStatus.inStock);
    expect(item(quantity: 20).progress, 1);
    expect(item(quantity: 5).progress, 0.5);
  });

  test('create, restock and deduction retries are idempotent and persistent',
      () async {
    await repository.createItem(item(), operationId: 'create-1');
    final initial = (await repository.watchItems().first).single;
    expect(initial.status, FertilizerStockStatus.out);

    final restock = purchase();
    await repository.restock(
      itemId: 'fertilizer-1',
      purchase: restock,
      operationId: restock.id,
    );
    await repository.restock(
      itemId: 'fertilizer-1',
      purchase: restock,
      operationId: restock.id,
    );
    expect((await repository.watchItems().first).single.quantity, 5);
    expect((await repository.watchPurchases().first).single.quantity, 5);

    await repository.deduct(
      itemId: 'fertilizer-1',
      quantity: 4,
      operationId: 'deduct-1',
    );
    await repository.deduct(
      itemId: 'fertilizer-1',
      quantity: 4,
      operationId: 'deduct-1',
    );
    final restarted = FirestoreFertilizerInventoryRepository(
      ownerUid: 'alice',
      firestore: db,
      auth: auth,
    );
    final finalItem = (await restarted.watchItems().first).single;
    expect(finalItem.quantity, 1);
    expect(finalItem.status, FertilizerStockStatus.low);
    expect(
      (await restarted.watchPurchases().first).single.itemName,
      item().name,
    );
  });

  test('deduction rejects negative, zero, non-finite and excess quantities',
      () async {
    final initialStock = purchase(id: 'initial-stock', quantity: 2);
    await repository.createItem(
      item(quantity: 2),
      operationId: initialStock.id,
      initialPurchase: initialStock,
    );
    for (final quantity in <double>[-1, 0, double.infinity, double.nan]) {
      await expectLater(
        repository.deduct(
          itemId: 'fertilizer-1',
          quantity: quantity,
          operationId: 'deduct-$quantity',
        ),
        throwsArgumentError,
      );
    }
    await expectLater(
      repository.deduct(
        itemId: 'fertilizer-1',
        quantity: 3,
        operationId: 'deduct-excess',
      ),
      throwsStateError,
    );
    await expectLater(
      repository.deduct(
        itemId: 'missing',
        quantity: 1,
        operationId: 'missing-item',
      ),
      throwsStateError,
    );
    expect((await repository.watchItems().first).single.quantity, 2);
  });

  test('restock validates matching units and operation IDs cannot be reused',
      () async {
    await repository.createItem(item(), operationId: 'create-1');
    final restock = purchase();
    await repository.restock(
      itemId: 'fertilizer-1',
      purchase: restock,
      operationId: restock.id,
    );
    await expectLater(
      repository.restock(
        itemId: 'fertilizer-1',
        purchase: purchase(quantity: 1),
        operationId: restock.id,
      ),
      throwsStateError,
    );
    await expectLater(
      repository.restock(
        itemId: 'missing',
        purchase: purchase(id: 'another-purchase', itemId: 'missing'),
        operationId: 'another-purchase',
      ),
      throwsStateError,
    );
    expect((await repository.watchItems().first).single.quantity, 5);
  });

  test('edit and delete persist without deleting purchase history', () async {
    await repository.createItem(item(), operationId: 'create-1');
    final restock = purchase();
    await repository.restock(
      itemId: 'fertilizer-1',
      purchase: restock,
      operationId: restock.id,
    );
    final loaded = (await repository.watchItems().first).single;
    await repository.updateItem(
      FertilizerInventoryItem(
        id: loaded.id,
        name: 'Updated fertilizer',
        description: 'Edited',
        category: FertilizerInventoryCategory.custom,
        quantity: 0,
        maximumQuantity: 8,
        lowStockThreshold: 1,
        unit: loaded.unit,
        createdAt: loaded.createdAt,
        updatedAt: DateTime.now(),
      ),
    );
    expect(
      (await repository.watchItems().first).single.status,
      FertilizerStockStatus.out,
    );
    await repository.deleteItem('fertilizer-1');
    expect(await repository.watchItems().first, isEmpty);
    expect(await repository.watchPurchases().first, hasLength(1));
  });

  test('invalid items and a stale authenticated owner cannot write', () async {
    expect(
      () => item(quantity: -1).validate(),
      throwsArgumentError,
    );
    expect(
      () => FertilizerInventoryItem(
        id: '../other',
        name: 'Invalid',
        description: '',
        category: FertilizerInventoryCategory.custom,
        quantity: 1,
        maximumQuantity: 2,
        lowStockThreshold: 0,
        unit: FertilizerInventoryUnit.pcs,
        createdAt: DateTime.utc(2026, 2, 2),
        updatedAt: DateTime.utc(2026, 2, 2),
      ).validate(),
      throwsArgumentError,
    );
    final bob = _User();
    when(() => bob.uid).thenReturn('bob');
    when(() => auth.currentUser).thenReturn(bob);
    await expectLater(
      repository.createItem(item(), operationId: 'create-1'),
      throwsStateError,
    );
    expect(
      (await db.collection('Farmers/alice/fertilizer_inventory').get()).docs,
      isEmpty,
    );
  });
}
