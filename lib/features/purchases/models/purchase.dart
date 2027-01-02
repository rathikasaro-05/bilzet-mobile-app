/// The kind of purchase recorded. Both add stock to inventory.
enum PurchaseType {
  purchase('Purchase (Stock In)'),
  wholesale('Wholesale');

  const PurchaseType(this.label);

  final String label;
}

/// One line of a purchase bill.
///
/// Stores a snapshot of the product's name and unit so old purchase history
/// remains readable even if the product is renamed or later deleted.
class PurchaseItem {
  const PurchaseItem({
    required this.productId,
    required this.productName,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
    required this.gstRate,
  });

  final String productId;
  final String productName;
  final String unit;
  final int quantity;
  final double unitPrice;
  final double gstRate;

  double get baseAmount => quantity * unitPrice;

  double get gstAmount => baseAmount * gstRate / 100;

  double get amount => baseAmount + gstAmount;
}

/// A saved purchase bill. Saving one increases stock in [ProductsNotifier].
class Purchase {
  const Purchase({
    required this.id,
    required this.billNo,
    required this.supplierId,
    required this.supplierName,
    required this.date,
    required this.type,
    required this.items,
    this.notes,
    required this.createdAt,
  });

  final String id;
  final String billNo;
  final String supplierId;
  final String supplierName;
  final DateTime date;
  final PurchaseType type;
  final List<PurchaseItem> items;
  final String? notes;
  final DateTime createdAt;

  int get itemCount => items.length;

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      items.fold(0.0, (sum, item) => sum + item.baseAmount);

  double get gstTotal => items.fold(0.0, (sum, item) => sum + item.gstAmount);

  double get totalAmount => items.fold(0.0, (sum, item) => sum + item.amount);
}
