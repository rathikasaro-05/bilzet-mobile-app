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

/// Form for creating a new product with all required fields and validation.
class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _hsnController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _openingStockController = TextEditingController(text: '0');
  final _minStockController = TextEditingController(text: '10');

  String? _category;
  String? _unit;
  double? _gstRate;

  @override
  void dispose() {
    _nameController.dispose();
    _hsnController.dispose();
    _sellingPriceController.dispose();
    _purchasePriceController.dispose();
    _openingStockController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final hsn = _hsnController.text.trim();
    ref.read(productsProvider.notifier).addProduct(
          name: _nameController.text.trim(),
          category: _category!,
          unit: _unit!,
          hsnCode: hsn.isEmpty ? null : hsn,
          sellingPrice: double.parse(_sellingPriceController.text.trim()),
          purchasePrice: double.parse(_purchasePriceController.text.trim()),
          gstRate: _gstRate!,
          openingStock: int.parse(_openingStockController.text.trim()),
          minStockLevel: int.parse(_minStockController.text.trim()),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Product added successfully')),
    );
    // Return to the list; if opened directly by URL, go there instead.
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.products);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          tooltip: 'Back',
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.products),
        ),
        title: const Text('Add Product'),
        centerTitle: true,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Product Name',
              hint: 'Enter product name',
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
                    decoration: const InputDecoration(labelText: 'GST Rate'),
                    items: [
                      for (final rate in ProductGstRates.list)
                        DropdownMenuItem(
                          value: rate,
                          child: Text('${rate.toStringAsFixed(0)}%'),
                        ),
                    ],
                    onChanged: (value) => setState(() => _gstRate = value),
                    validator: (value) =>
                        value == null ? 'Please select a GST rate' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'HSN Code',
              hint: 'e.g. 2501',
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
                    hint: '₹0.00',
                    controller: _sellingPriceController,
                    prefixIcon: Icons.currency_rupee,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    validator: (value) =>
                        ProductValidators.price(value, 'Selling Price'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: 'Purchase Price',
                    hint: '₹0.00',
                    controller: _purchasePriceController,
                    prefixIcon: Icons.shopping_bag_outlined,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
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
                    label: 'Opening Stock',
                    hint: '0',
                    controller: _openingStockController,
                    prefixIcon: Icons.add_box_outlined,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    validator: (value) => ProductValidators.nonNegativeQuantity(
                      value,
                      'Opening Stock',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: 'Minimum Stock Level',
                    hint: '10',
                    controller: _minStockController,
                    prefixIcon: Icons.low_priority,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    validator: (value) => ProductValidators.nonNegativeQuantity(
                      value,
                      'Minimum Stock Level',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Save Product',
              icon: Icons.save_outlined,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
