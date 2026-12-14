import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../application/medical_visit_providers.dart';
import '../../domain/visit_models.dart';

class AddEditVisitScreen extends ConsumerStatefulWidget {
  const AddEditVisitScreen({super.key, this.existing});

  final MedicalVisit? existing;

  @override
  ConsumerState<AddEditVisitScreen> createState() => _AddEditVisitScreenState();
}

class _AddEditVisitScreenState extends ConsumerState<AddEditVisitScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _doctorController;
  late final TextEditingController _specialtyController;
  late final TextEditingController _hospitalController;
  late final TextEditingController _addressController;
  late final TextEditingController _symptomsController;
  late DateTime _dateTime;
  bool _notifyEnabled = false;
  NotifyLeadTime _leadTime = NotifyLeadTime.twoHours;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _doctorController = TextEditingController(text: e?.doctorName ?? '');
    _specialtyController = TextEditingController(text: e?.specialty ?? '');
    _hospitalController = TextEditingController(text: e?.hospitalName ?? '');
    _addressController = TextEditingController(text: e?.hospitalAddress ?? '');
    _symptomsController = TextEditingController(text: e?.symptoms ?? '');
    _dateTime = e?.dateTime ?? DateTime.now().add(const Duration(days: 1));
    _notifyEnabled = e?.notifyEnabled ?? false;
    _leadTime = e?.notifyLeadTime ?? NotifyLeadTime.twoHours;
  }

  @override
  void dispose() {
    _doctorController.dispose();
    _specialtyController.dispose();
    _hospitalController.dispose();
    _addressController.dispose();
    _symptomsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit visit' : 'Log a visit')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(HBSpacing.lg),
          children: [
            TextFormField(
              controller: _doctorController,
              decoration: const InputDecoration(labelText: 'Doctor name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: HBSpacing.md),
            TextFormField(
              controller: _specialtyController,
              decoration: const InputDecoration(labelText: 'Specialty'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: HBSpacing.md),
            TextFormField(
              controller: _hospitalController,
              decoration: const InputDecoration(labelText: 'Hospital / clinic'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: HBSpacing.md),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Hospital address (optional)',
              ),
            ),
            const SizedBox(height: HBSpacing.md),
            TextFormField(
              controller: _symptomsController,
              decoration: const InputDecoration(
                labelText: 'Symptoms (optional)',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: HBSpacing.md),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date & time'),
              subtitle: Text(
                '${_dateTime.day}/${_dateTime.month}/${_dateTime.year} '
                '${_dateTime.hour.toString().padLeft(2, '0')}:'
                '${_dateTime.minute.toString().padLeft(2, '0')}',
              ),
              trailing: const Icon(Icons.edit_calendar_outlined),
              onTap: _pickDateTime,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Remind me'),
              value: _notifyEnabled,
              onChanged: (v) => setState(() => _notifyEnabled = v),
            ),
            if (_notifyEnabled)
              DropdownButtonFormField<NotifyLeadTime>(
                value: _leadTime,
                decoration: const InputDecoration(labelText: 'Remind me'),
                items: NotifyLeadTime.values
                    .map(
                      (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _leadTime = v ?? _leadTime),
              ),
            const SizedBox(height: HBSpacing.xl),
            ElevatedButton(
              onPressed: _saving ? null : _onSave,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEditing ? 'Save changes' : 'Add visit'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateTime),
    );
    if (time == null) return;
    setState(() {
      _dateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final visit = MedicalVisit(
      id: widget.existing?.id ?? '',
      dateTime: _dateTime,
      doctorName: _doctorController.text.trim(),
      specialty: _specialtyController.text.trim(),
      hospitalName: _hospitalController.text.trim(),
      hospitalAddress: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      symptoms: _symptomsController.text.trim().isEmpty
          ? null
          : _symptomsController.text.trim(),
      notifyEnabled: _notifyEnabled,
      notifyLeadTime: _notifyEnabled ? _leadTime : null,
      linkedRecordIds: widget.existing?.linkedRecordIds ?? const [],
      notes: widget.existing?.notes,
    );

    final controller = ref.read(medicalVisitListProvider.notifier);
    if (_isEditing) {
      await controller.updateVisit(visit);
    } else {
      await controller.createVisit(visit);
    }

    if (mounted) Navigator.pop(context);
  }
}
