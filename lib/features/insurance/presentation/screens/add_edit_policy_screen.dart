import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../application/insurance_providers.dart';
import '../../domain/insurance_models.dart';

class AddEditPolicyScreen extends ConsumerStatefulWidget {
  const AddEditPolicyScreen({super.key, this.existing});

  final InsurancePolicy? existing;

  @override
  ConsumerState<AddEditPolicyScreen> createState() =>
      _AddEditPolicyScreenState();
}

class _AddEditPolicyScreenState extends ConsumerState<AddEditPolicyScreen> {
  final _formKey = GlobalKey<FormState>();

  late InsurancePlanType _planType;
  late final TextEditingController _providerController;
  late final TextEditingController _policyNumberController;
  late final TextEditingController _sumInsuredController;
  late final TextEditingController _premiumController;
  DateTime? _startDate;
  DateTime? _expiryDate;
  String? _policyDocumentPath;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _planType = existing?.planType ?? InsurancePlanType.individualHealth;
    _providerController = TextEditingController(
      text: existing?.providerName ?? '',
    );
    _policyNumberController = TextEditingController(
      text: existing?.policyNumber ?? '',
    );
    _sumInsuredController = TextEditingController(
      text: existing?.sumInsured.toStringAsFixed(0) ?? '',
    );
    _premiumController = TextEditingController(
      text: existing?.premiumAmount.toStringAsFixed(0) ?? '',
    );
    _startDate = existing?.startDate;
    _expiryDate = existing?.expiryDate;
    _policyDocumentPath = existing?.policyDocumentPath;
  }

  @override
  void dispose() {
    _providerController.dispose();
    _policyNumberController.dispose();
    _sumInsuredController.dispose();
    _premiumController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit policy' : 'Add policy')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(HBSpacing.lg),
          children: [
            DropdownButtonFormField<InsurancePlanType>(
              initialValue: _planType,
              decoration: const InputDecoration(labelText: 'Plan type'),
              items: InsurancePlanType.values
                  .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                  .toList(),
              onChanged: (v) => setState(() => _planType = v!),
            ),
            Padding(
              padding: const EdgeInsets.only(
                top: HBSpacing.xs,
                bottom: HBSpacing.md,
              ),
              child: Text(
                _planType.suitableFor,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            TextFormField(
              controller: _providerController,
              decoration: const InputDecoration(
                labelText: 'Insurance provider',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: HBSpacing.md),
            TextFormField(
              controller: _policyNumberController,
              decoration: const InputDecoration(labelText: 'Policy number'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: HBSpacing.md),
            TextFormField(
              controller: _sumInsuredController,
              decoration: const InputDecoration(labelText: 'Sum insured (₹)'),
              keyboardType: TextInputType.number,
              validator: (v) => (v == null || double.tryParse(v) == null)
                  ? 'Enter a number'
                  : null,
            ),
            const SizedBox(height: HBSpacing.md),
            TextFormField(
              controller: _premiumController,
              decoration: const InputDecoration(
                labelText: 'Premium amount (₹)',
              ),
              keyboardType: TextInputType.number,
              validator: (v) => (v == null || double.tryParse(v) == null)
                  ? 'Enter a number'
                  : null,
            ),
            const SizedBox(height: HBSpacing.md),
            _DatePickerRow(
              label: 'Start date',
              value: _startDate,
              onPick: (d) => setState(() => _startDate = d),
            ),
            const SizedBox(height: HBSpacing.md),
            _DatePickerRow(
              label: 'Expiry date',
              value: _expiryDate,
              onPick: (d) => setState(() => _expiryDate = d),
            ),
            const SizedBox(height: HBSpacing.md),
            OutlinedButton.icon(
              onPressed: _pickDocumentImage,
              icon: const Icon(Icons.description_outlined),
              label: Text(
                _policyDocumentPath == null
                    ? 'Attach policy document'
                    : 'Document attached',
              ),
            ),
            const SizedBox(height: HBSpacing.xl),
            FilledButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Save changes' : 'Add policy'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDocumentImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() => _policyDocumentPath = file.path);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _expiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please set both start and expiry dates')),
      );
      return;
    }

    final policy = InsurancePolicy(
      id: widget.existing?.id ?? '',
      planType: _planType,
      providerName: _providerController.text.trim(),
      policyNumber: _policyNumberController.text.trim(),
      sumInsured: double.parse(_sumInsuredController.text),
      premiumAmount: double.parse(_premiumController.text),
      startDate: _startDate!,
      expiryDate: _expiryDate!,
      policyDocumentPath: _policyDocumentPath,
      familyMemberId: widget.existing?.familyMemberId,
    );

    final controller = ref.read(insuranceControllerProvider.notifier);
    if (_isEditing) {
      controller.updatePolicy(policy);
    } else {
      controller.addPolicy(policy);
    }
    Navigator.of(context).pop();
  }
}

class _DatePickerRow extends StatelessWidget {
  const _DatePickerRow({
    required this.label,
    required this.value,
    required this.onPick,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(
        value == null
            ? 'Not set'
            : '${value!.day}/${value!.month}/${value!.year}',
      ),
      trailing: const Icon(Icons.calendar_today_outlined),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) onPick(picked);
      },
    );
  }
}
