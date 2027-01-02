import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_screen.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../inventory/models/product.dart';
import '../../inventory/providers/products_provider.dart';
import '../models/purchase.dart';
import '../models/supplier.dart';
import '../providers/purchases_provider.dart';
import '../providers/suppliers_provider.dart';
import '../validators/purchase_validators.dart';
import '../widgets/empty_state_card.dart';

/// Tasks 4, 5, 8, 9, 10: create a purchase from a selected supplier and shared
/// product list, edit quantities/prices, confirm, and increase stock.
class NewPurchaseScreen extends ConsumerStatefulWidget {
  const NewPurchaseScreen({super.key});

  @override
  ConsumerState<NewPurchaseScreen> createState() => _NewPurchaseScreenState();
}

class _PurchaseLine {
  _PurchaseLine(this.product)
      : quantityController = TextEditingController(text: '1'),
        priceController =
            TextEditingController(text: '${product.purchasePrice}');

  final Product product;
  final TextEditingController quantityController;
  final TextEditingController priceController;

  void dispose() {
    quantityController.dispose();
    priceController.dispose();
  }

  double get parsedPrice =>
      double.tryParse(priceController.text.trim()) ?? product.purchasePrice;

  int get parsedQuantity =>
      int.tryParse(quantityController.text.trim()) ?? 1;
}

class _NewPurchaseScreenState extends ConsumerState<NewPurchaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _notesController = TextEditingController();
  final _lines = <_PurchaseLine>[];

  String? _supplierId;
  DateTime _purchaseDate = DateTime.now();
  PurchaseType _type = PurchaseType.purchase;

  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _dateController.text =
        '${_purchaseDate.day.toString().padLeft(2, '0')}/'
        '${_purchaseDate.month.toString().padLeft(2, '0')}/'
        '${_purchaseDate.year}';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    // When opened from Supplier Details, preselect that supplier.
    // GoRouterState.of must be called here, not in initState, because it
    // depends on the inherited ModalRoute.
    final extra = GoRouterState.of(context).extra;
    if (extra is String) _supplierId = extra;
  }

  @override
  void dispose() {
    _dateController.dispose();
    _notesController.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _purchaseDate = picked;
      _dateController.text = '${picked.day.toString().padLeft(2, '0')}/'
          '${picked.month.toString().padLeft(2, '0')}/${picked.year}';
    });
  }

  Future<void> _pickSupplier(List<Supplier> suppliers) async {
    final chosen = await showModalBottomSheet<Supplier>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => _SupplierPickerSheet(suppliers: suppliers),
    );
    if (chosen != null && mounted) {
      setState(() => _supplierId = chosen.id);
    }
  }

  Future<void> _pickProduct(List<Product> products) async {
    final chosen = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => _ProductPickerSheet(products: products),
    );
    if (chosen != null && mounted) {
      setState(() {
        final existing = _lines.where((l) => l.product.id == chosen.id).firstOrNull;
        if (existing != null) {
          // Add one more unit if the same product is picked again.
          existing.quantityController.text =
              '${existing.parsedQuantity + 1}';
        } else {
          _lines.add(_PurchaseLine(chosen));
        }
      });
    }
  }

  double get _subtotal => _lines.fold(
      0.0, (sum, line) => sum + line.parsedQuantity * line.parsedPrice);

  double get _gstTotal => _lines.fold(
      0.0,
      (sum, line) =>
          sum + line.parsedQuantity * line.parsedPrice * line.product.gstRate / 100);

  double get _total => _subtotal + _gstTotal;

  void _confirmPurchase() {
    final supplier = ref
        .read(suppliersProvider)
        .where((s) => s.id == _supplierId)
        .firstOrNull;
    if (supplier == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a supplier')),
      );
      return;
    }
    if (_lines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one product')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final items = [
      for (final line in _lines)
        PurchaseItem(
          productId: line.product.id,
          productName: line.product.name,
          unit: line.product.unit,
          quantity: line.parsedQuantity,
          unitPrice: line.parsedPrice,
          gstRate: line.product.gstRate,
        ),
    ];

    final purchase = ref.read(purchasesProvider.notifier).savePurchase(
          supplierId: supplier.id,
          items: items,
          date: _purchaseDate,
          type: _type,
          notes: _notesController.text,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Purchase Completed! Stock has been updated successfully '
          'in your inventory',
        ),
      ),
    );
    // Replace the form so the user cannot accidentally save the same bill twice.
    context.go(AppRoutes.purchasePath(purchase.id), extra: true);
  }

  @override
  Widget build(BuildContext context) {
    final suppliers = ref.watch(suppliersProvider);
    final products = ref.watch(productsProvider);
    final selectedSupplier =
        suppliers.where((s) => s.id == _supplierId).firstOrNull;

    return AppScreen(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          tooltip: 'Back',
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.purchases),
        ),
        title: const Text('New Purchase'),
        centerTitle: true,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Supplier',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            if (suppliers.isEmpty)
              EmptyStateCard(
                icon: Icons.storefront_outlined,
                title: 'No Suppliers Yet',
                message: 'Add a supplier before recording a purchase.',
                actionLabel: 'Add Supplier',
                onAction: () => context.push(AppRoutes.addSupplier),
              )
            else
              Material(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: () => _pickSupplier(suppliers),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selectedSupplier == null
                            ? AppColors.error
                            : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          color: AppColors.blue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Select Supplier',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                              Text(
                                selectedSupplier?.name ?? 'Tap to choose a supplier',
                                style: TextStyle(
                                  color: selectedSupplier == null
                                      ? AppColors.error
                                      : AppColors.primary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (selectedSupplier != null)
                                Text(
                                  selectedSupplier.phone,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down,
                            color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 18),
            const Text(
              'Purchase Details',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _dateController,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(
                labelText: 'Purchase Date',
                prefixIcon: Icon(Icons.calendar_today_outlined),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Purchase Date is required'
                  : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<PurchaseType>(
              initialValue: _type,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Purchase Type'),
              items: [
                for (final type in PurchaseType.values)
                  DropdownMenuItem(value: type, child: Text(type.label)),
              ],
              onChanged: (value) =>
                  setState(() => _type = value ?? PurchaseType.purchase),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Notes',
              hint: 'Add purchase notes',
              controller: _notesController,
              prefixIcon: Icons.notes,
              isOptional: true,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Purchase Items',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (products.isNotEmpty)
                  Flexible(
                    child: FittedBox(
                      child: TextButton.icon(
                        onPressed: () => _pickProduct(products),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add More Products'),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (products.isEmpty)
              EmptyStateCard(
                icon: Icons.inventory_2_outlined,
                title: 'No Products Yet',
                message: 'Add products in Inventory before making a purchase.',
                actionLabel: 'Add Product',
                onAction: () => context.push(AppRoutes.addProduct),
              )
            else if (_lines.isEmpty)
              OutlinedButton.icon(
                onPressed: () => _pickProduct(products),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Product'),
              )
            else ...[
              for (var index = 0; index < _lines.length; index++) ...[
                _PurchaseLineCard(
                  line: _lines[index],
                  index: index,
                  onChanged: () => setState(() {}),
                  onRemove: () {
                    setState(() {
                      _lines[index].dispose();
                      _lines.removeAt(index);
                    });
                  },
                ),
                const SizedBox(height: 10),
              ],
            ],
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _SummaryRow(label: 'Subtotal', value: AppFormat.rupees(_subtotal)),
                  const SizedBox(height: 6),
                  _SummaryRow(label: 'GST', value: AppFormat.rupees(_gstTotal)),
                  const Divider(height: 18, color: AppColors.border),
                  _SummaryRow(
                    label: 'Total Amount',
                    value: AppFormat.rupees(_total),
                    emphasize: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            AppButton(
              label: 'Confirm Purchase',
              icon: Icons.check_circle_outline,
              onPressed: _confirmPurchase,
            ),
          ],
        ),
      ),
    );
  }
}

class _PurchaseLineCard extends StatelessWidget {
  const _PurchaseLineCard({
    required this.line,
    required this.index,
    required this.onChanged,
    required this.onRemove,
  });

  final _PurchaseLine line;
  final int index;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${index + 1}. ${line.product.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Remove item',
                icon: const Icon(Icons.delete_outline,
                    color: AppColors.danger, size: 20),
                onPressed: onRemove,
              ),
            ],
          ),
          Text(
            '${line.product.unit}  •  Available: '
            '${line.product.currentStock} ${line.product.unit}  •  '
            'GST ${line.product.gstRate.toStringAsFixed(0)}%',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: line.quantityController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => onChanged(),
                  decoration: const InputDecoration(labelText: 'Quantity'),
                  validator: PurchaseValidators.quantity,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: line.priceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => onChanged(),
                  decoration: const InputDecoration(labelText: 'Purchase Price'),
                  validator: PurchaseValidators.unitPrice,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Amount: ${AppFormat.rupees(line.parsedQuantity * line.parsedPrice)}',
              style: const TextStyle(
                color: AppColors.blue,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: emphasize ? AppColors.primary : AppColors.textSecondary,
              fontSize: emphasize ? 15 : 13,
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.primary,
              fontSize: emphasize ? 17 : 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _SupplierPickerSheet extends StatefulWidget {
  const _SupplierPickerSheet({required this.suppliers});

  final List<Supplier> suppliers;

  @override
  State<_SupplierPickerSheet> createState() => _SupplierPickerSheetState();
}

class _SupplierPickerSheetState extends State<_SupplierPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final matches = widget.suppliers
        .where((s) =>
            s.name.toLowerCase().contains(_query.toLowerCase()) ||
            s.phone.contains(_query))
        .toList();

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Select Supplier',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              hintText: 'Search by name or mobile',
              prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 12),
          if (matches.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No matching suppliers',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: matches.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, index) {
                  final supplier = matches[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    leading: const Icon(
                      Icons.storefront_outlined,
                      color: AppColors.blue,
                    ),
                    title: Text(supplier.name),
                    subtitle: Text(supplier.phone),
                    onTap: () => Navigator.pop(context, supplier),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ProductPickerSheet extends StatefulWidget {
  const _ProductPickerSheet({required this.products});

  final List<Product> products;

  @override
  State<_ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<_ProductPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final matches = widget.products
        .where((p) => p.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Select Product',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              hintText: 'Search products',
              prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 12),
          if (matches.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No matching products',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: matches.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, index) {
                  final product = matches[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    leading: const Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.blue,
                    ),
                    title: Text(product.name),
                    subtitle: Text(
                      'Stock: ${product.currentStock} ${product.unit}  •  '
                      '${AppFormat.rupees(product.purchasePrice)}',
                    ),
                    onTap: () => Navigator.pop(context, product),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
