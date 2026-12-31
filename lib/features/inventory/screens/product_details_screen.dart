import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_screen.dart';
import '../../../core/widgets/app_text_field.dart';
import '../models/product.dart';
import '../providers/products_provider.dart';
import '../validators/product_validators.dart';
import '../widgets/stock_status_badge.dart';

/// Displays every stored detail of one product, its current stock, stock
/// history and the Edit / Delete actions.
class ProductDetailsScreen extends ConsumerWidget {
  const ProductDetailsScreen({super.key, required this.id});

  final String id;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref,
      Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Delete product?',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'Are you sure you want to delete ${product.name}? '
          'This action cannot be undone.',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: AppColors.white,
              minimumSize: const Size(88, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    ref.read(productsProvider.notifier).deleteProduct(product.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Product deleted successfully')),
    );
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.products);
    }
  }

  Future<void> _updateMinimumLevel(
      BuildContext context, WidgetRef ref, Product product) async {
    final newLevel = await showDialog<int>(
      context: context,
      builder: (_) => _MinimumStockDialog(currentLevel: product.minStockLevel),
    );
    if (newLevel == null || !context.mounted) return;

    ref.read(productsProvider.notifier).updateMinStockLevel(id, newLevel);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Minimum stock level updated')),
    );
  }

  void _goBack(BuildContext context) => context.canPop()
      ? context.pop()
      : context.go(AppRoutes.products);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productByIdProvider(id));

    return AppScreen(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          tooltip: 'Back',
          onPressed: () => _goBack(context),
        ),
        title: const Text('Product Details'),
        centerTitle: true,
        actions: [
          if (product != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              tooltip: 'Edit Product',
              onPressed: () =>
                  context.push(AppRoutes.productPath(id, '/edit')),
            ),
        ],
      ),
      child: product == null
          ? _MissingProduct(onBack: () => _goBack(context))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Product header + current stock.
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              product.name,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StockStatusBadge(status: product.status),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${product.category}  •  ${product.unit}'
                        '${product.hsnCode == null ? '' : '  •  HSN ${product.hsnCode}'}',
                        style: const TextStyle(
                          color: AppColors.lightBackground,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Current Stock',
                        style: TextStyle(
                          color: AppColors.lightBackground,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${product.currentStock} ${product.unit}',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (product.isLowStock || product.isOutOfStock) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: Color(0xFFFFD89B),
                              size: 17,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                product.isOutOfStock
                                    ? 'Out of stock — stock in to continue selling'
                                    : 'Low stock — minimum level is '
                                        '${product.minStockLevel} ${product.unit}',
                                style: const TextStyle(
                                  color: Color(0xFFFFD89B),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Stock In',
                        icon: Icons.add_circle_outline,
                        height: 46,
                        onPressed: () => context.push(
                          AppRoutes.productPath(id, '/stock-in'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        label: 'Stock Out',
                        icon: Icons.remove_circle_outline,
                        variant: AppButtonVariant.outlined,
                        height: 46,
                        onPressed: () => context.push(
                          AppRoutes.productPath(id, '/stock-out'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warningBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.low_priority,
                        color: AppColors.warning,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Minimum Stock Level',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${product.minStockLevel} ${product.unit} — low-stock '
                              'warning at or below this level',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            _updateMinimumLevel(context, ref, product),
                        child: const Text('Update'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Product Information',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(
                        left: ('Selling Price', AppFormat.rupees(product.sellingPrice)),
                        right: ('Purchase Price', AppFormat.rupees(product.purchasePrice)),
                      ),
                      const Divider(height: 22),
                      _InfoRow(
                        left: ('GST Rate', '${product.gstRate.toStringAsFixed(0)}%'),
                        right: ('Price with GST', AppFormat.rupees(product.priceWithGst)),
                      ),
                      const Divider(height: 22),
                      _InfoRow(
                        left: ('Minimum Stock Level',
                            '${product.minStockLevel} ${product.unit}'),
                        right: ('Opening Stock',
                            '${product.openingStock} ${product.unit}'),
                      ),
                      const Divider(height: 22),
                      _InfoRow(
                        left: ('Category', product.category),
                        right: ('Unit', product.unit),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: 'Edit Product',
                  icon: Icons.edit_outlined,
                  onPressed: () => context.push(
                    AppRoutes.productPath(id, '/edit'),
                  ),
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Delete Product',
                  icon: Icons.delete_outline,
                  variant: AppButtonVariant.outlined,
                  onPressed: () => _confirmDelete(context, ref, product),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Stock History',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                if (product.movements.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Center(
                      child: Text(
                        'No stock movements yet.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        for (final movement in product.movements)
                          _MovementTile(movement: movement),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.left, required this.right});

  final (String label, String value) left;
  final (String label, String value) right;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _InfoCell(label: left.$1, value: left.$2)),
        const SizedBox(width: 12),
        Expanded(child: _InfoCell(label: right.$1, value: right.$2)),
      ],
    );
  }
}

class _InfoCell extends StatelessWidget {
  const _InfoCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _MovementTile extends StatelessWidget {
  const _MovementTile({required this.movement});

  final StockMovement movement;

  @override
  Widget build(BuildContext context) {
    final isIn = movement.type == StockMovementType.stockIn;
    final color = isIn ? AppColors.success : AppColors.danger;

    return ListTile(
      dense: true,
      leading: CircleAvatar(
        backgroundColor: isIn
            ? AppColors.successBackground
            : AppColors.dangerBackground,
        child: Icon(
          isIn ? Icons.arrow_downward : Icons.arrow_upward,
          color: color,
          size: 18,
        ),
      ),
      title: Text(
        '${isIn ? 'Stock In' : 'Stock Out'}  •  ${movement.quantity}',
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        [
          movement.remarks,
          movement.referenceNo == null ? null : 'Ref: ${movement.referenceNo}',
          AppFormat.dateTime(movement.createdAt),
        ].whereType<String>().join('  •  '),
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
      ),
    );
  }
}

/// Dialog used to change the minimum stock level from Product Details.
class _MinimumStockDialog extends StatefulWidget {
  const _MinimumStockDialog({required this.currentLevel});

  final int currentLevel;

  @override
  State<_MinimumStockDialog> createState() => _MinimumStockDialogState();
}

class _MinimumStockDialogState extends State<_MinimumStockDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller =
      TextEditingController(text: '${widget.currentLevel}');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text(
        'Minimum Stock Level',
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: Form(
        key: _formKey,
        child: AppTextField(
          label: 'Minimum Stock Level',
          controller: _controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          validator: (value) => ProductValidators.nonNegativeQuantity(
            value,
            'Minimum Stock Level',
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              int.parse(_controller.text.trim()),
            );
          },
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(88, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _MissingProduct extends StatelessWidget {
  const _MissingProduct({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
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
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 18),
          AppButton(label: 'Back to Products', onPressed: onBack),
        ],
      ),
    );
  }
}
