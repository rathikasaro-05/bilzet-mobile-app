import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_screen.dart';
import '../../../core/widgets/app_text_field.dart';
import '../providers/products_provider.dart';
import '../validators/product_validators.dart';
import '../widgets/stock_status_badge.dart';

/// Whether the screen is adding stock (purchase) or removing stock (sale).
enum StockMovementMode { stockIn, stockOut }

/// Shared form for "Stock In (Add Stock)" and "Stock Out (Remove Stock)".
///
/// Quantity must be greater than zero, and Stock Out can never exceed the
/// available quantity. The provider also clamps at zero as a safety net.
class StockMovementScreen extends ConsumerStatefulWidget {
  const StockMovementScreen({
    super.key,
    required this.id,
    required this.mode,
  });

  final String id;
  final StockMovementMode mode;

  @override
  ConsumerState<StockMovementScreen> createState() =>
      _StockMovementScreenState();
}

class _StockMovementScreenState extends ConsumerState<StockMovementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _referenceController = TextEditingController();
  final _remarksController = TextEditingController();

  bool get _isStockIn => widget.mode == StockMovementMode.stockIn;

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    _referenceController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  String? _validateQuantity(String? value, int available, String unit) {
    final error = ProductValidators.positiveQuantity(value, 'Quantity');
    if (error != null) return error;

    final quantity = int.parse(value!.trim());
    if (!_isStockIn && quantity > available) {
      return 'Cannot remove $quantity. Only $available $unit available';
    }
    return null;
  }

  void _submit(int available, String unit) {
    if (!_formKey.currentState!.validate()) return;

    final quantity = int.parse(_quantityController.text.trim());
    final remarks = _remarksController.text.trim();
    final notifier = ref.read(productsProvider.notifier);

    if (_isStockIn) {
      final priceText = _priceController.text.trim();
      notifier.stockIn(
        widget.id,
        quantity: quantity,
        unitPrice: priceText.isEmpty ? null : double.parse(priceText),
        referenceNo: _referenceController.text.trim().isEmpty
            ? null
            : _referenceController.text.trim(),
        remarks: remarks.isEmpty ? null : remarks,
      );
    } else {
      notifier.stockOut(
        widget.id,
        quantity: quantity,
        remarks: remarks.isEmpty ? null : remarks,
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isStockIn ? 'Stock added successfully' : 'Stock removed successfully',
        ),
      ),
    );
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.productPath(widget.id));
    }
  }

  void _goBack() => context.canPop()
      ? context.pop()
      : context.go(AppRoutes.productPath(widget.id));

  @override
  Widget build(BuildContext context) {
    final product = ref.watch(productByIdProvider(widget.id));

    return AppScreen(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          tooltip: 'Back',
          onPressed: _goBack,
        ),
        title: Text(_isStockIn ? 'Stock In (Add Stock)' : 'Stock Out'),
        centerTitle: true,
      ),
      child: product == null
          ? const Center(
              child: Text(
                'Product Not Found',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${product.category}  •  ${product.unit}',
                                style: const TextStyle(
                                  color: AppColors.lightBackground,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Current Stock: ${product.currentStock} ${product.unit}',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        StockStatusBadge(status: product.status),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    label: 'Quantity',
                    hint: _isStockIn ? 'e.g. 100' : 'e.g. 5',
                    controller: _quantityController,
                    prefixIcon: Icons.numbers,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    validator: (value) => _validateQuantity(
                      value,
                      product.currentStock,
                      product.unit,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_isStockIn) ...[
                    AppTextField(
                      label: 'Purchase Price',
                      hint: '₹ per unit',
                      controller: _priceController,
                      isOptional: true,
                      prefixIcon: Icons.currency_rupee,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          ProductValidators.optionalNonNegativePrice(
                        value,
                        'Purchase Price',
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Bill / Reference No.',
                      hint: 'e.g. PI-002134',
                      controller: _referenceController,
                      prefixIcon: Icons.receipt_long_outlined,
                      isOptional: true,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 14),
                  ],
                  AppTextField(
                    label: 'Remarks',
                    hint: _isStockIn
                        ? 'e.g. Purchased from supplier'
                        : 'e.g. Sold to customer (Counter)',
                    controller: _remarksController,
                    isOptional: true,
                    prefixIcon: Icons.notes,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) =>
                        _submit(product.currentStock, product.unit),
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: _isStockIn ? 'Add Stock' : 'Remove Stock',
                    icon: _isStockIn
                        ? Icons.add_circle_outline
                        : Icons.remove_circle_outline,
                    onPressed: () =>
                        _submit(product.currentStock, product.unit),
                  ),
                ],
              ),
            ),
    );
  }
}
