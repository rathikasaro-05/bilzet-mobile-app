import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_screen.dart';
import '../../../core/widgets/app_text_field.dart';
import '../models/product.dart';
import '../providers/products_provider.dart';
import '../validators/product_validators.dart';

/// Edits an existing product's details, prices, GST, current stock and
/// minimum stock level. All fields are validated before saving.
class EditProductScreen extends ConsumerStatefulWidget {
  const EditProductScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends ConsumerState<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _hsnController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _currentStockController = TextEditingController();
  final _minStockController = TextEditingController();

  String? _category;
  String? _unit;
  double? _gstRate;

  @override
  void initState() {
    super.initState();
    final product = ref.read(productByIdProvider(widget.id));
    if (product != null) {
      _nameController.text = product.name;
      _hsnController.text = product.hsnCode ?? '';
      _sellingPriceController.text = product.sellingPrice.toString();
      _purchasePriceController.text = product.purchasePrice.toString();
      _currentStockController.text = product.currentStock.toString();
      _minStockController.text = product.minStockLevel.toString();
      _category = product.category;
      _unit = product.unit;
      _gstRate = product.gstRate;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hsnController.dispose();
    _sellingPriceController.dispose();
    _purchasePriceController.dispose();
    _currentStockController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final hsn = _hsnController.text.trim();
    ref.read(productsProvider.notifier).updateProduct(
          widget.id,
          name: _nameController.text.trim(),
          category: _category!,
          unit: _unit!,
          hsnCode: hsn.isEmpty ? null : hsn,
          sellingPrice: double.parse(_sellingPriceController.text.trim()),
          purchasePrice: double.parse(_purchasePriceController.text.trim()),
          gstRate: _gstRate!,
          currentStock: int.parse(_currentStockController.text.trim()),
          minStockLevel: int.parse(_minStockController.text.trim()),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Product updated successfully')),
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
        title: const Text('Edit Product'),
        centerTitle: true,
      ),
      child: product == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.search_off, size: 48, color: AppColors.blue),
                  const SizedBox(height: 12),
                  const Text(
                    'Product Not Found',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'This product may have been deleted.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppButton(
                    label: 'Back to Products',
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(AppRoutes.products),
                  ),
                ],
              ),
            )
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: 'Product Name',
                    controller: _nameController,
                    prefixIcon: Icons.inventory_2_outlined,
                    textInputAction: TextInputAction.next,
                    validator: ProductValidators.name,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      for (final category in ProductCategories.list)
                        DropdownMenuItem(value: category, child: Text(category)),
                    ],
                    onChanged: (value) => setState(() => _category = value),
                    validator: (value) =>
                        value == null ? 'Please select a category' : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _unit,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Unit'),
                          items: [
                            for (final unit in ProductUnits.list)
                              DropdownMenuItem(value: unit, child: Text(unit)),
                          ],
                          onChanged: (value) => setState(() => _unit = value),
                          validator: (value) =>
                              value == null ? 'Please select a unit' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<double>(
                          initialValue: _gstRate,
                          isExpanded: true,
                          decoration:
                              const InputDecoration(labelText: 'GST Rate'),
                          items: [
                            for (final rate in ProductGstRates.list)
                              DropdownMenuItem(
                                value: rate,
                                child: Text('${rate.toStringAsFixed(0)}%'),
                              ),
                          ],
                          onChanged: (value) =>
                              setState(() => _gstRate = value),
                          validator: (value) => value == null
                              ? 'Please select a GST rate'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'HSN Code',
                    controller: _hsnController,
                    isOptional: true,
                    prefixIcon: Icons.numbers,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    validator: ProductValidators.hsnCode,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Selling Price',
                          controller: _sellingPriceController,
                          prefixIcon: Icons.currency_rupee,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          validator: (value) =>
                              ProductValidators.price(value, 'Selling Price'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          label: 'Purchase Price',
                          controller: _purchasePriceController,
                          prefixIcon: Icons.shopping_bag_outlined,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          validator: (value) =>
                              ProductValidators.price(value, 'Purchase Price'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Current Stock',
                          controller: _currentStockController,
                          prefixIcon: Icons.inventory,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          validator: (value) =>
                              ProductValidators.nonNegativeQuantity(
                            value,
                            'Current Stock',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          label: 'Minimum Stock Level',
                          controller: _minStockController,
                          prefixIcon: Icons.low_priority,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          validator: (value) =>
                              ProductValidators.nonNegativeQuantity(
                            value,
                            'Minimum Stock Level',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Changing Current Stock records a Stock In/Out entry in '
                    'Stock History.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 22),
                  AppButton(
                    label: 'Save Changes',
                    icon: Icons.save_outlined,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
    );
  }
}
