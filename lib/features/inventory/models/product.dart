/// Fixed categories shown in the Product List filter and Add/Edit form.
abstract final class ProductCategories {
  static const List<String> list = [
    'Grocery',
    'Dairy',
    'Beverages',
    'Personal Care',
    'Home Care',
    'Snacks & Foods',
  ];
}

/// Units available when creating or editing a product.
abstract final class ProductUnits {
  static const List<String> list = ['kg', 'g', 'L', 'ml', 'pcs'];
}

/// Indian GST slabs supported by the product form.
abstract final class ProductGstRates {
  static const List<double> list = [0, 5, 12, 18, 28];
}

/// Visual stock state of a product, computed from its quantities.
enum StockStatus { inStock, lowStock, outOfStock }

/// Whether stock was added (purchase) or removed (sale / adjustment).
enum StockMovementType { stockIn, stockOut }

/// One stock entry in a product's "Stock History".
///
/// Stored as an immutable object so Riverpod only rebuilds widgets whose
/// product list actually changed.
class StockMovement {
  const StockMovement({
    required this.id,
    required this.type,
    required this.quantity,
    this.unitPrice,
    this.referenceNo,
    this.remarks,
    required this.createdAt,
  });

  final String id;
  final StockMovementType type;
  final int quantity;
  final double? unitPrice;
  final String? referenceNo;
  final String? remarks;
  final DateTime createdAt;
}

/// Shared Product model for BILZET (agreed with the team before coding).
///
/// All fields are `final`. To change a product we call [copyWith], which
/// returns a brand-new Product. Status, GST amount and price-with-GST are
/// *computed* getters so they can never go out of sync with stored numbers.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    this.hsnCode,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.gstRate,
    required this.openingStock,
    required this.currentStock,
    this.minStockLevel = 10,
    this.movements = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String category;
  final String unit;
  final String? hsnCode;
  final double purchasePrice;
  final double sellingPrice;
  final double gstRate;
  final int openingStock;

  /// Always >= 0. Stock Out never allows this to become negative.
  final int currentStock;

  /// Minimum quantity before the product is highlighted as "Low Stock".
  final int minStockLevel;

  /// Newest movement first.
  final List<StockMovement> movements;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isOutOfStock => currentStock <= 0;

  bool get isLowStock =>
      !isOutOfStock && minStockLevel > 0 && currentStock <= minStockLevel;

  StockStatus get status {
    if (isOutOfStock) return StockStatus.outOfStock;
    if (isLowStock) return StockStatus.lowStock;
    return StockStatus.inStock;
  }

  double get gstAmount => sellingPrice * gstRate / 100;
  double get priceWithGst => sellingPrice + gstAmount;

  Product copyWith({
    String? id,
    String? name,
    String? category,
    String? unit,
    String? hsnCode,
    bool clearHsnCode = false,
    double? purchasePrice,
    double? sellingPrice,
    double? gstRate,
    int? openingStock,
    int? currentStock,
    int? minStockLevel,
    List<StockMovement>? movements,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      hsnCode: clearHsnCode ? null : (hsnCode ?? this.hsnCode),
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      gstRate: gstRate ?? this.gstRate,
      openingStock: openingStock ?? this.openingStock,
      currentStock: currentStock ?? this.currentStock,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      movements: movements ?? this.movements,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
