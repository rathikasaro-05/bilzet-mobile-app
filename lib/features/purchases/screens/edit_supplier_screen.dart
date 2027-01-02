import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_screen.dart';
import '../providers/suppliers_provider.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/supplier_form.dart';

/// Task 2: Edit an existing supplier's contact and address details.
class EditSupplierScreen extends ConsumerWidget {
  const EditSupplierScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supplier = ref.watch(supplierByIdProvider(id));

    return AppScreen(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          tooltip: 'Back',
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.suppliers),
        ),
        title: const Text('Edit Supplier'),
        centerTitle: true,
      ),
      child: supplier == null
          ? EmptyStateCard(
              icon: Icons.person_off_outlined,
              title: 'Supplier Not Found',
              message: 'This supplier may have been deleted.',
              secondaryLabel: 'Back to Suppliers',
              onSecondary: () => context.go(AppRoutes.suppliers),
            )
          : SupplierForm(
              existing: supplier,
              submitLabel: 'Update Supplier',
              onSubmit: ({
                required name,
                required phone,
                required email,
                required gstin,
                required address,
              }) {
                ref.read(suppliersProvider.notifier).updateSupplier(
                      id,
                      name: name,
                      phone: phone,
                      email: email,
                      gstin: gstin,
                      address: address,
                    );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Supplier updated successfully'),
                  ),
                );
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.supplierPath(id));
                }
              },
            ),
    );
  }
}
