import 'fertilizer_inventory.dart';

abstract interface class FertilizerInventoryRepository {
  String get ownerUid;
  bool get isCurrentOwner;
  Stream<String?> get authChanges;
  String newId();
  Stream<List<FertilizerInventoryItem>> watchItems();
  Stream<List<FertilizerPurchase>> watchPurchases();
  Future<void> createItem(
    FertilizerInventoryItem item, {
    required String operationId,
    FertilizerPurchase? initialPurchase,
  });
  Future<void> updateItem(FertilizerInventoryItem item);
  Future<void> deleteItem(String itemId);
  Future<void> restock({
    required String itemId,
    required FertilizerPurchase purchase,
    required String operationId,
  });
  Future<void> deduct({
    required String itemId,
    required double quantity,
    required String operationId,
  });
}
