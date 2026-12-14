import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../application/immunization_providers.dart';
import '../../domain/immunization_models.dart';

class AddEditImmunizationScreen extends ConsumerStatefulWidget {
  const AddEditImmunizationScreen({super.key, this.existing});

  final ImmunizationRecord? existing;

  @override
  ConsumerState<AddEditImmunizationScreen> createState() =>
      _AddEditImmunizationScreenState();
}

class _AddEditImmunizationScreenState
    extends ConsumerState<AddEditImmunizationScreen> {
  final _formKey = GlobalKey<FormState>();

  late VaccineCategory _category;
  CovidVaccine? _covidVaccine;
  late final TextEditingController _vaccineNameController;
  late final TextEditingController _doseLabelController;
  late final TextEditingController _providerController;
  late bool _administered;
  DateTime? _administrationDate;
  DateTime? _nextDoseDate;
  late bool _reminderEnabled;
  String? _certificateImagePath;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _category = existing?.category ?? VaccineCategory.covid19;
    if (_category == VaccineCategory.covid19) {
      _covidVaccine = CovidVaccine.values
          .where((v) => v.label == existing?.vaccineName)
          .cast<CovidVaccine?>()
          .firstWhere((_) => true, orElse: () => null);
    }
    _vaccineNameController = TextEditingController(
      text: existing?.vaccineName ?? '',
    );
    _doseLabelController = TextEditingController(
      text: existing?.doseLabel ?? '',
    );
    _providerController = TextEditingController(text: existing?.provider ?? '');
    _administered = existing?.administered ?? true;
    _administrationDate = existing?.administrationDate;
    _nextDoseDate = existing?.nextDoseDate;
    _reminderEnabled = existing?.reminderEnabled ?? false;
    _certificateImagePath = existing?.certificateImagePath;
  }

  @override
  void dispose() {
    _vaccineNameController.dispose();
    _doseLabelController.dispose();
    _providerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit record' : 'Add immunization'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(HBSpacing.lg),
          children: [
            SegmentedButton<VaccineCategory>(
              segments: const [
                ButtonSegment(
                  value: VaccineCategory.covid19,
                  label: Text('COVID-19'),
                ),
                ButtonSegment(value: VaccineCategory.kids, label: Text('Kids')),
                ButtonSegment(
                  value: VaccineCategory.other,
                  label: Text('Other'),
                ),
              ],
              selected: {_category},
              onSelectionChanged: (s) => setState(() => _category = s.first),
            ),
            const SizedBox(height: HBSpacing.lg),
            if (_category == VaccineCategory.covid19)
              DropdownButtonFormField<CovidVaccine>(
                initialValue: _covidVaccine,
                decoration: const InputDecoration(labelText: 'Vaccine'),
                items: CovidVaccine.values
                    .map(
                      (v) => DropdownMenuItem(value: v, child: Text(v.label)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _covidVaccine = v),
                validator: (v) => v == null ? 'Select a vaccine' : null,
              )
            else
              TextFormField(
                controller: _vaccineNameController,
                decoration: const InputDecoration(labelText: 'Vaccine name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            const SizedBox(height: HBSpacing.md),
            TextFormField(
              controller: _doseLabelController,
              decoration: const InputDecoration(
                labelText: 'Dose (e.g. Dose 1, Booster)',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: HBSpacing.md),
            SwitchListTile(
              title: const Text('Already administered'),
              value: _administered,
              onChanged: (v) => setState(() => _administered = v),
            ),
            if (_administered) ...[
              _DatePickerRow(
                label: 'Date given',
                value: _administrationDate,
                onPick: (d) => setState(() => _administrationDate = d),
              ),
              const SizedBox(height: HBSpacing.md),
              TextFormField(
                controller: _providerController,
                decoration: const InputDecoration(
                  labelText: 'Provider / clinic (optional)',
                ),
              ),
            ] else
              _DatePickerRow(
                label: 'Next dose due',
                value: _nextDoseDate,
                onPick: (d) => setState(() => _nextDoseDate = d),
              ),
            const SizedBox(height: HBSpacing.md),
            SwitchListTile(
              title: const Text('Remind me'),
              value: _reminderEnabled,
              onChanged: (v) => setState(() => _reminderEnabled = v),
            ),
            const SizedBox(height: HBSpacing.md),
            OutlinedButton.icon(
              onPressed: _pickCertificateImage,
              icon: const Icon(Icons.badge_outlined),
              label: Text(
                _certificateImagePath == null
                    ? 'Attach certificate'
                    : 'Certificate attached',
              ),
            ),
            const SizedBox(height: HBSpacing.xl),
            FilledButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Save changes' : 'Add record'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickCertificateImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() => _certificateImagePath = file.path);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final vaccineName = _category == VaccineCategory.covid19
        ? _covidVaccine!.label
        : _vaccineNameController.text.trim();

    final record = ImmunizationRecord(
      id: widget.existing?.id ?? '',
      category: _category,
      vaccineName: vaccineName,
      doseLabel: _doseLabelController.text.trim(),
      administered: _administered,
      administrationDate: _administered ? _administrationDate : null,
      nextDoseDate: _administered ? null : _nextDoseDate,
      provider: _providerController.text.trim().isEmpty
          ? null
          : _providerController.text.trim(),
      certificateImagePath: _certificateImagePath,
      reminderEnabled: _reminderEnabled,
      familyMemberId: widget.existing?.familyMemberId,
    );

    final controller = ref.read(immunizationControllerProvider.notifier);
    if (_isEditing) {
      controller.update(record);
    } else {
      controller.add(record);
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
