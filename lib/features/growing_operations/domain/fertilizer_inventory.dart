/// Preserve leading zeroes and case; scanner terminators are trimmed.
String normalizeInventoryBarcode(String value) {
  final code = value.trim();
  if (code.isEmpty ||
      code.length > 128 ||
      !RegExp(r'^[\x20-\x7E]+$').hasMatch(code)) {
    throw const FormatException('Invalid barcode');
  }
  return code;
}

class FertilizerBarcodeInUse implements Exception {
  const FertilizerBarcodeInUse();
}

enum FertilizerInventoryCategory {
  fertilizer,
  growBags,
  seeds,
  dripEmitters,
  custom,
}

enum FertilizerInventoryUnit { g, kg, ml, L, pcs }

enum FertilizerStockStatus { inStock, low, out }

class FertilizerInventoryItem {
  const FertilizerInventoryItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.quantity,
    required this.maximumQuantity,
    required this.lowStockThreshold,
    required this.unit,
    required this.createdAt,
    required this.updatedAt,
    this.barcode,
  });

  final String id;
  final String name;
  final String description;
  final String? barcode;
  final FertilizerInventoryCategory category;
  final double quantity;
  final double maximumQuantity;
  final double lowStockThreshold;
  final FertilizerInventoryUnit unit;
  final DateTime createdAt;
  final DateTime updatedAt;

  FertilizerStockStatus get status {
    if (quantity <= 0) return FertilizerStockStatus.out;
    if (quantity <= lowStockThreshold) return FertilizerStockStatus.low;
    return FertilizerStockStatus.inStock;
  }

  double get progress => (quantity / maximumQuantity).clamp(0, 1).toDouble();

  void validate() {
    if (barcode != null && normalizeInventoryBarcode(barcode!) != barcode) {
      throw ArgumentError('Barcode must be normalized.');
    }
    if (id.isEmpty || id.contains('/') || id == '.' || id == '..') {
      throw ArgumentError.value(id, 'id', 'Invalid inventory item ID.');
    }
    if (name.trim().isEmpty || name.trim().length > 120) {
      throw ArgumentError.value(
        name,
        'name',
        'Enter a name up to 120 characters.',
      );
    }
    if (description.length > 500) {
      throw ArgumentError.value(
        description,
        'description',
        'Description must be at most 500 characters.',
      );
    }
    if (!quantity.isFinite || quantity < 0) {
      throw ArgumentError.value(
        quantity,
        'quantity',
        'Quantity must be zero or more.',
      );
    }
    if (!maximumQuantity.isFinite || maximumQuantity <= 0) {
      throw ArgumentError.value(
        maximumQuantity,
        'maximumQuantity',
        'Reference quantity must be greater than zero.',
      );
    }
    if (!lowStockThreshold.isFinite || lowStockThreshold < 0) {
      throw ArgumentError.value(
        lowStockThreshold,
        'lowStockThreshold',
        'Low-stock threshold must be zero or more.',
      );
    }
    if (lowStockThreshold > maximumQuantity) {
      throw ArgumentError.value(
        lowStockThreshold,
        'lowStockThreshold',
        'Low-stock threshold cannot exceed the reference quantity.',
      );
    }
  }
}

class FertilizerPurchase {
  const FertilizerPurchase({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.purchasedAt,
    required this.supplier,
    required this.totalPriceLkr,
    required this.notes,
  });

  final String id;
  final String itemId;
  final String itemName;
  final double quantity;
  final FertilizerInventoryUnit unit;
  final DateTime purchasedAt;
  final String supplier;
  final double totalPriceLkr;
  final String notes;

  void validate() {
    if (id.isEmpty || id.contains('/') || id == '.' || id == '..') {
      throw ArgumentError.value(id, 'id', 'Invalid purchase ID.');
    }
    if (itemId.isEmpty || itemId.contains('/')) {
      throw ArgumentError.value(itemId, 'itemId', 'Invalid inventory item ID.');
    }
    if (itemName.trim().isEmpty || itemName.trim().length > 120) {
      throw ArgumentError.value(itemName, 'itemName', 'Invalid item name.');
    }
    if (!quantity.isFinite || quantity <= 0) {
      throw ArgumentError.value(
        quantity,
        'quantity',
        'Purchase quantity must be positive.',
      );
    }
    if (!totalPriceLkr.isFinite || totalPriceLkr < 0) {
      throw ArgumentError.value(
        totalPriceLkr,
        'totalPriceLkr',
        'Price must be zero or more.',
      );
    }
    if (supplier.length > 120 || notes.length > 500) {
      throw ArgumentError('Supplier or notes exceed the allowed length.');
    }
  }
}
