import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/fertilizer_inventory.dart';
import '../domain/fertilizer_inventory_repository.dart';

class FirestoreFertilizerInventoryRepository
    implements FertilizerInventoryRepository {
  FirestoreFertilizerInventoryRepository({
    required this.ownerUid,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  @override
  final String ownerUid;

  @override
  bool get isCurrentOwner => _auth.currentUser?.uid == ownerUid;

  @override
  Stream<String?> get authChanges =>
      _auth.authStateChanges().map((user) => user?.uid).distinct();

  CollectionReference<Map<String, dynamic>> get _items => _db
      .collection('Farmers')
      .doc(ownerUid)
      .collection('fertilizer_inventory');

  CollectionReference<Map<String, dynamic>> get _purchases => _db
      .collection('Farmers')
      .doc(ownerUid)
      .collection('fertilizer_purchase_history');

  CollectionReference<Map<String, dynamic>> get _operations => _db
      .collection('Farmers')
      .doc(ownerUid)
      .collection('fertilizer_inventory_operations');

  void _guard() {
    if (!isCurrentOwner) {
      throw StateError('The signed-in account has changed.');
    }
  }

  @override
  String newId() => _items.doc().id;

  @override
  Stream<List<FertilizerInventoryItem>> watchItems() {
    _guard();
    return _items.snapshots().map((snapshot) {
      _guard();
      final items = snapshot.docs
          .map((document) => decodeItem(document.id, document.data()))
          .toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return items;
    });
  }

  @override
  Stream<List<FertilizerPurchase>> watchPurchases() {
    _guard();
    return _purchases
        .orderBy('purchasedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      _guard();
      return snapshot.docs
          .map((document) => decodePurchase(document.id, document.data()))
          .toList(growable: false);
    });
  }

  @override
  Future<void> createItem(
    FertilizerInventoryItem item, {
    required String operationId,
    FertilizerPurchase? initialPurchase,
  }) async {
    _guard();
    item.validate();
    await _checkBarcode(item);
    _validateOperationId(operationId);
    if (initialPurchase != null) {
      initialPurchase.validate();
      if (initialPurchase.id != operationId ||
          initialPurchase.itemId != item.id ||
          initialPurchase.itemName != item.name ||
          initialPurchase.quantity != item.quantity ||
          initialPurchase.unit != item.unit) {
        throw ArgumentError(
          'Initial purchase does not match the inventory item.',
        );
      }
    } else if (item.quantity > 0) {
      throw ArgumentError('Initial stock must have a purchase history record.');
    }

    final itemRef = _items.doc(item.id);
    final operationRef = _operations.doc(operationId);
    final purchaseRef = _purchases.doc(operationId);
    await _db.runTransaction((transaction) async {
      _guard();
      final itemSnapshot = await transaction.get(itemRef);
      final operationSnapshot = await transaction.get(operationRef);
      final purchaseSnapshot =
          initialPurchase == null ? null : await transaction.get(purchaseRef);
      if (operationSnapshot.exists) {
        _assertSameOperation(
          operationSnapshot.data()!,
          itemId: item.id,
          type: 'create',
          quantity: item.quantity,
          unit: item.unit.name,
        );
        if (!itemSnapshot.exists ||
            (initialPurchase != null && !(purchaseSnapshot?.exists ?? false))) {
          throw StateError('The inventory creation record is incomplete.');
        }
        return;
      }
      if (itemSnapshot.exists || (purchaseSnapshot?.exists ?? false)) {
        throw StateError('This inventory item already exists.');
      }
      final now = FieldValue.serverTimestamp();
      transaction
        ..set(itemRef, _encodeItem(item, createdAt: now, updatedAt: now))
        ..set(operationRef, {
          'itemId': item.id,
          'type': 'create',
          'quantity': item.quantity,
          'unit': item.unit.name,
          'createdAt': now,
        });
      if (initialPurchase != null) {
        transaction.set(
          purchaseRef,
          _encodePurchase(initialPurchase, createdAt: now),
        );
      }
    });
    _guard();
  }

  Future<void> _checkBarcode(FertilizerInventoryItem item) async {
    if (item.barcode == null) return;
    final matches =
        await _items.where('barcode', isEqualTo: item.barcode).get();
    _guard();
    if (matches.docs.any((doc) => doc.id != item.id)) {
      throw const FertilizerBarcodeInUse();
    }
  }

  @override
  Future<void> updateItem(FertilizerInventoryItem item) async {
    _guard();
    item.validate();
    await _checkBarcode(item);
    final reference = _items.doc(item.id);
    await _db.runTransaction((transaction) async {
      _guard();
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) {
        throw StateError('This inventory item no longer exists.');
      }
      transaction.update(reference, {
        'name': item.name.trim(),
        'description': item.description.trim(),
        'barcode': item.barcode ?? FieldValue.delete(),
        'category': item.category.name,
        'quantity': item.quantity,
        'maximumQuantity': item.maximumQuantity,
        'lowStockThreshold': item.lowStockThreshold,
        'unit': item.unit.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    _guard();
  }

  @override
  Future<void> deleteItem(String itemId) async {
    _guard();
    _validateDocumentId(itemId, 'itemId');
    final reference = _items.doc(itemId);
    await _db.runTransaction((transaction) async {
      _guard();
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) {
        throw StateError('This inventory item no longer exists.');
      }
      transaction.delete(reference);
    });
    _guard();
  }

  @override
  Future<void> restock({
    required String itemId,
    required FertilizerPurchase purchase,
    required String operationId,
  }) async {
    _guard();
    _validateDocumentId(itemId, 'itemId');
    _validateOperationId(operationId);
    purchase.validate();
    if (purchase.id != operationId || purchase.itemId != itemId) {
      throw ArgumentError('Purchase does not match the restock operation.');
    }
    final itemRef = _items.doc(itemId);
    final operationRef = _operations.doc(operationId);
    final purchaseRef = _purchases.doc(operationId);
    await _db.runTransaction((transaction) async {
      _guard();
      final itemSnapshot = await transaction.get(itemRef);
      final operationSnapshot = await transaction.get(operationRef);
      final purchaseSnapshot = await transaction.get(purchaseRef);
      if (operationSnapshot.exists) {
        _assertSameOperation(
          operationSnapshot.data()!,
          itemId: itemId,
          type: 'restock',
          quantity: purchase.quantity,
          unit: purchase.unit.name,
        );
        if (!purchaseSnapshot.exists) {
          throw StateError('The purchase history record is missing.');
        }
        return;
      }
      if (purchaseSnapshot.exists) {
        throw StateError('This purchase has already been recorded.');
      }
      if (!itemSnapshot.exists) {
        throw StateError('This inventory item no longer exists.');
      }
      final item = decodeItem(itemId, itemSnapshot.data()!);
      if (item.unit != purchase.unit) {
        throw ArgumentError('Restock units must match the inventory item.');
      }
      final now = FieldValue.serverTimestamp();
      transaction
        ..update(itemRef, {
          'quantity': item.quantity + purchase.quantity,
          'updatedAt': now,
        })
        ..set(operationRef, {
          'itemId': itemId,
          'type': 'restock',
          'quantity': purchase.quantity,
          'unit': purchase.unit.name,
          'createdAt': now,
        })
        ..set(purchaseRef, _encodePurchase(purchase, createdAt: now));
    });
    _guard();
  }

  @override
  Future<void> deduct({
    required String itemId,
    required double quantity,
    required String operationId,
  }) async {
    _guard();
    _validateDocumentId(itemId, 'itemId');
    _validateOperationId(operationId);
    if (!quantity.isFinite || quantity <= 0) {
      throw ArgumentError.value(
        quantity,
        'quantity',
        'Deduction must be positive.',
      );
    }
    final itemRef = _items.doc(itemId);
    final operationRef = _operations.doc(operationId);
    await _db.runTransaction((transaction) async {
      _guard();
      final itemSnapshot = await transaction.get(itemRef);
      final operationSnapshot = await transaction.get(operationRef);
      if (operationSnapshot.exists) {
        final unit = operationSnapshot.data()!['unit'];
        if (unit is! String) {
          throw const FormatException('Malformed inventory operation.');
        }
        _assertSameOperation(
          operationSnapshot.data()!,
          itemId: itemId,
          type: 'deduct',
          quantity: quantity,
          unit: unit,
        );
        return;
      }
      if (!itemSnapshot.exists) {
        throw StateError('This inventory item no longer exists.');
      }
      final item = decodeItem(itemId, itemSnapshot.data()!);
      if (quantity > item.quantity) {
        throw StateError('Deduction exceeds the available stock.');
      }
      final now = FieldValue.serverTimestamp();
      transaction
        ..update(itemRef, {
          'quantity': item.quantity - quantity,
          'updatedAt': now,
        })
        ..set(operationRef, {
          'itemId': itemId,
          'type': 'deduct',
          'quantity': quantity,
          'unit': item.unit.name,
          'createdAt': now,
        });
    });
    _guard();
  }

  static Map<String, dynamic> _encodeItem(
    FertilizerInventoryItem item, {
    required Object createdAt,
    required Object updatedAt,
  }) =>
      {
        'name': item.name.trim(),
        'description': item.description.trim(),
        if (item.barcode != null) 'barcode': item.barcode,
        'category': item.category.name,
        'quantity': item.quantity,
        'maximumQuantity': item.maximumQuantity,
        'lowStockThreshold': item.lowStockThreshold,
        'unit': item.unit.name,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  static Map<String, dynamic> _encodePurchase(
    FertilizerPurchase purchase, {
    required Object createdAt,
  }) =>
      {
        'itemId': purchase.itemId,
        'itemName': purchase.itemName.trim(),
        'quantity': purchase.quantity,
        'unit': purchase.unit.name,
        'purchasedAt': FieldValue.serverTimestamp(),
        'supplier': purchase.supplier.trim(),
        'totalPriceLkr': purchase.totalPriceLkr,
        'notes': purchase.notes.trim(),
        'createdAt': createdAt,
      };

  static FertilizerInventoryItem decodeItem(
    String id,
    Map<String, dynamic> data,
  ) {
    final createdAt = data['createdAt'];
    final updatedAt = data['updatedAt'];
    final category = data['category'];
    final unit = data['unit'];
    if (createdAt is! Timestamp ||
        updatedAt is! Timestamp ||
        category is! String ||
        unit is! String) {
      throw const FormatException('Malformed inventory item.');
    }
    final item = FertilizerInventoryItem(
      id: id,
      name: data['name'] as String,
      description: data['description'] as String,
      barcode: data['barcode'] as String?,
      category: FertilizerInventoryCategory.values.byName(category),
      quantity: (data['quantity'] as num).toDouble(),
      maximumQuantity: (data['maximumQuantity'] as num).toDouble(),
      lowStockThreshold: (data['lowStockThreshold'] as num).toDouble(),
      unit: FertilizerInventoryUnit.values.byName(unit),
      createdAt: createdAt.toDate(),
      updatedAt: updatedAt.toDate(),
    )..validate();
    return item;
  }

  static FertilizerPurchase decodePurchase(
    String id,
    Map<String, dynamic> data,
  ) {
    final purchasedAt = data['purchasedAt'];
    if (purchasedAt is! Timestamp) {
      throw const FormatException('Malformed purchase history record.');
    }
    final purchase = FertilizerPurchase(
      id: id,
      itemId: data['itemId'] as String,
      itemName: data['itemName'] as String,
      quantity: (data['quantity'] as num).toDouble(),
      unit: FertilizerInventoryUnit.values.byName(data['unit'] as String),
      purchasedAt: purchasedAt.toDate(),
      supplier: data['supplier'] as String,
      totalPriceLkr: (data['totalPriceLkr'] as num).toDouble(),
      notes: data['notes'] as String,
    )..validate();
    return purchase;
  }

  static void _assertSameOperation(
    Map<String, dynamic> operation, {
    required String itemId,
    required String type,
    required double quantity,
    required String unit,
  }) {
    if (operation['itemId'] != itemId ||
        operation['type'] != type ||
        (operation['quantity'] as num?)?.toDouble() != quantity ||
        operation['unit'] != unit) {
      throw StateError(
        'This operation ID was already used for another change.',
      );
    }
  }

  static void _validateOperationId(String id) =>
      _validateDocumentId(id, 'operationId');

  static void _validateDocumentId(String id, String name) {
    if (id.isEmpty || id.contains('/') || id == '.' || id == '..') {
      throw ArgumentError.value(id, name, 'Invalid document ID.');
    }
  }
}
