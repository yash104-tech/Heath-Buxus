import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../application/medication_providers.dart';
import '../../domain/medication_models.dart';

/// Add/edit form for a medication. Not yet wired into go_router — push with
/// `Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditMedicationScreen()))`.
class AddEditMedicationScreen extends ConsumerStatefulWidget {
  const AddEditMedicationScreen({super.key, this.existing});

  final Medication? existing;

  @override
  ConsumerState<AddEditMedicationScreen> createState() =>
      _AddEditMedicationScreenState();
}

class _AddEditMedicationScreenState
    extends ConsumerState<AddEditMedicationScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _doseController;
  MedicineType _type = MedicineType.tablet;
  int _timesPerDay = 1;
  late DateTime _startDate;
  int _durationDays = 7;
  RepeatSchedule? _repeatSchedule;
  List<TimeOfDayValue> _reminderTimes = [
    const TimeOfDayValue(hour: 9, minute: 0),
  ];
  bool _alarmEnabled = true;
  MedicationSnoozeDuration _snoozeDuration =
      MedicationSnoozeDuration.fifteenMin;
  String? _prescriptionImagePath;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _doseController = TextEditingController(text: existing?.doseAmount ?? '');
    _type = existing?.type ?? MedicineType.tablet;
    _timesPerDay = existing?.timesPerDay ?? 1;
    _startDate = existing?.startDate ?? DateTime.now();
    _durationDays = existing?.durationDays ?? 7;
    _repeatSchedule = existing?.repeatSchedule;
    _reminderTimes =
        existing?.reminderTimes.toList() ??
        [const TimeOfDayValue(hour: 9, minute: 0)];
    _alarmEnabled = existing?.alarmEnabled ?? true;
    _snoozeDuration =
        existing?.snoozeDuration ?? MedicationSnoozeDuration.fifteenMin;
    _prescriptionImagePath = existing?.prescriptionImagePath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _doseController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _addReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _reminderTimes = [
          ..._reminderTimes,
          TimeOfDayValue(hour: picked.hour, minute: picked.minute),
        ];
      });
    }
  }

  void _removeReminderTime(int index) {
    setState(() {
      final updated = _reminderTimes.toList()..removeAt(index);
      _reminderTimes = updated;
    });
  }

  Future<void> _pickPrescriptionImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _prescriptionImagePath = picked.path);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_reminderTimes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one reminder time.')),
      );
      return;
    }

    final medication = Medication(
      id:
          widget.existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      type: _type,
      doseAmount: _doseController.text.trim(),
      timesPerDay: _timesPerDay,
      startDate: _startDate,
      durationDays: _durationDays,
      repeatSchedule: _repeatSchedule,
      reminderTimes: _reminderTimes,
      alarmEnabled: _alarmEnabled,
      snoozeDuration: _snoozeDuration,
      prescriptionImagePath: _prescriptionImagePath,
    );

    final controller = ref.read(medicationListProvider.notifier);
    if (_isEditing) {
      await controller.updateMedication(medication);
    } else {
      await controller.createMedication(medication);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Medication' : 'Add Medication'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(HBSpacing.lg),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Medicine name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: HBSpacing.md),
            Text('Type', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: HBSpacing.xs),
            Wrap(
              spacing: HBSpacing.sm,
              children: MedicineType.values.map((t) {
                return ChoiceChip(
                  label: Text(t.label),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                );
              }).toList(),
            ),
            const SizedBox(height: HBSpacing.md),
            TextFormField(
              controller: _doseController,
              decoration: const InputDecoration(labelText: 'Dose (e.g. 500mg)'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: HBSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Times per day',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: _timesPerDay > 1
                      ? () => setState(() => _timesPerDay--)
                      : null,
                ),
                Text('$_timesPerDay'),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => setState(() => _timesPerDay++),
                ),
              ],
            ),
            const SizedBox(height: HBSpacing.md),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Start date'),
              subtitle: Text(
                '${_startDate.year}-${_startDate.month.toString().padLeft(2, '0')}-'
                '${_startDate.day.toString().padLeft(2, '0')}',
              ),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickStartDate,
            ),
            const SizedBox(height: HBSpacing.sm),
            TextFormField(
              initialValue: '$_durationDays',
              decoration: const InputDecoration(labelText: 'Duration (days)'),
              keyboardType: TextInputType.number,
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null || n <= 0) return 'Enter a valid number of days';
                return null;
              },
              onChanged: (v) {
                final n = int.tryParse(v);
                if (n != null) _durationDays = n;
              },
            ),
            const SizedBox(height: HBSpacing.md),
            DropdownButtonFormField<RepeatSchedule?>(
              value: _repeatSchedule,
              decoration: const InputDecoration(labelText: 'Repeat (optional)'),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('Do not repeat'),
                ),
                ...RepeatSchedule.values.map(
                  (r) => DropdownMenuItem(value: r, child: Text(r.label)),
                ),
              ],
              onChanged: (v) => setState(() => _repeatSchedule = v),
            ),
            const SizedBox(height: HBSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Reminder times',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton.icon(
                  onPressed: _addReminderTime,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            ..._reminderTimes.asMap().entries.map((entry) {
              final index = entry.key;
              final time = entry.value;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.access_time),
                title: Text(time.label),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _removeReminderTime(index),
                ),
              );
            }),
            const SizedBox(height: HBSpacing.md),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Alarm reminders'),
              value: _alarmEnabled,
              onChanged: (v) => setState(() => _alarmEnabled = v),
            ),
            if (_alarmEnabled)
              DropdownButtonFormField<MedicationSnoozeDuration>(
                value: _snoozeDuration,
                decoration: const InputDecoration(labelText: 'Snooze duration'),
                items: MedicationSnoozeDuration.values
                    .map(
                      (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _snoozeDuration = v);
                },
              ),
            const SizedBox(height: HBSpacing.lg),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.image_outlined),
              title: Text(
                _prescriptionImagePath == null
                    ? 'Attach prescription (optional)'
                    : 'Prescription image attached',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickPrescriptionImage,
            ),
            const SizedBox(height: HBSpacing.xl),
            FilledButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Save changes' : 'Add medication'),
            ),
          ],
        ),
      ),
    );
  }
}
