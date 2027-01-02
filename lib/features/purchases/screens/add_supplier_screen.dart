import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_screen.dart';
import '../providers/suppliers_provider.dart';
import '../widgets/supplier_form.dart';

/// Task 2: Add a new supplier (name, mobile, address and optional GSTIN/email).
class AddSupplierScreen extends ConsumerWidget {
  const AddSupplierScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScreen(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          tooltip: 'Back',
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.suppliers),
        ),
        title: const Text('Add Supplier'),
        centerTitle: true,
      ),
      child: SupplierForm(
        submitLabel: 'Save Supplier',
        onSubmit: ({
          required name,
          required phone,
          required email,
          required gstin,
          required address,
        }) {
          ref.read(suppliersProvider.notifier).addSupplier(
                name: name,
                phone: phone,
                email: email,
                gstin: gstin,
                address: address,
              );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Supplier added successfully')),
          );
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppRoutes.suppliers);
          }
        },
      ),
    );
  }
}
