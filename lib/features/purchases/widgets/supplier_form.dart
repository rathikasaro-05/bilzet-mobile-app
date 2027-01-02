import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../models/supplier.dart';
import '../validators/purchase_validators.dart';

/// Reusable form for both Add Supplier and Edit Supplier screens.
///
/// Required: Supplier Name, Phone Number, Address.
/// Optional: Email, GSTIN (15 alphanumeric characters when entered).
class SupplierForm extends StatefulWidget {
  const SupplierForm({
    super.key,
    this.existing,
    required this.submitLabel,
    required this.onSubmit,
  });

  final Supplier? existing;
  final String submitLabel;
  final void Function({
    required String name,
    required String phone,
    required String email,
    required String gstin,
    required String address,
  }) onSubmit;

  @override
  State<SupplierForm> createState() => _SupplierFormState();
}

class _SupplierFormState extends State<SupplierForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.existing?.name ?? '');
  late final TextEditingController _phone =
      TextEditingController(text: widget.existing?.phone ?? '');
  late final TextEditingController _email =
      TextEditingController(text: widget.existing?.email ?? '');
  late final TextEditingController _gstin =
      TextEditingController(text: widget.existing?.gstin ?? '');
  late final TextEditingController _address =
      TextEditingController(text: widget.existing?.address ?? '');

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _gstin.dispose();
    _address.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(
      name: _name.text,
      phone: _phone.text,
      email: _email.text,
      gstin: _gstin.text,
      address: _address.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Supplier Name',
            hint: 'Enter supplier name',
            controller: _name,
            prefixIcon: Icons.storefront_outlined,
            textInputAction: TextInputAction.next,
            validator: PurchaseValidators.supplierName,
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Phone Number',
            hint: '10-digit mobile number',
            controller: _phone,
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: PurchaseValidators.phone,
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Email',
            hint: 'Enter email address',
            controller: _email,
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: PurchaseValidators.email,
            isOptional: true,
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'GSTIN',
            hint: '15-character GSTIN',
            controller: _gstin,
            prefixIcon: Icons.numbers,
            textInputAction: TextInputAction.next,
            validator: PurchaseValidators.gstin,
            isOptional: true,
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Address',
            hint: 'Enter full address',
            controller: _address,
            prefixIcon: Icons.location_on_outlined,
            maxLines: 2,
            validator: PurchaseValidators.address,
          ),
          const SizedBox(height: 24),
          AppButton(
            label: widget.submitLabel,
            icon: Icons.save_outlined,
            onPressed: _save,
          ),
          const SizedBox(height: 12),
          const Text(
            'All details stay on this device until a backend is connected.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
