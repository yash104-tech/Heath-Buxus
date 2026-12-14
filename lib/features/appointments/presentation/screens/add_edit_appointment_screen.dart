import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../application/appointment_providers.dart';
import '../../domain/appointment_models.dart';

/// Also used for rescheduling: pass [existing] and a new date/time will
/// be recorded as a [RescheduleEvent] rather than a plain edit.
class AddEditAppointmentScreen extends ConsumerStatefulWidget {
  const AddEditAppointmentScreen({super.key, this.existing});

  final Appointment? existing;

  @override
  ConsumerState<AddEditAppointmentScreen> createState() =>
      _AddEditAppointmentScreenState();
}

class _AddEditAppointmentScreenState
    extends ConsumerState<AddEditAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _doctorController;
  late final TextEditingController _specialtyController;
  late final TextEditingController _hospitalController;
  late DateTime _dateTime;
  bool _notifyEnabled = false;
  AppointmentNotifyLeadTime _leadTime = AppointmentNotifyLeadTime.oneDay;
  bool _saving = false;

  bool get _isReschedule => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _doctorController = TextEditingController(text: e?.doctorName ?? '');
    _specialtyController = TextEditingController(text: e?.specialty ?? '');
    _hospitalController = TextEditingController(text: e?.hospitalName ?? '');
    _dateTime = e?.dateTime ?? DateTime.now().add(const Duration(days: 1));
    _notifyEnabled = e?.notifyEnabled ?? false;
    _leadTime = e?.notifyLeadTime ?? AppointmentNotifyLeadTime.oneDay;
  }

  @override
  void dispose() {
    _doctorController.dispose();
    _specialtyController.dispose();
    _hospitalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isReschedule ? 'Reschedule appointment' : 'Book appointment',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(HBSpacing.lg),
          children: [
            TextFormField(
              controller: _doctorController,
              enabled: !_isReschedule,
              decoration: const InputDecoration(labelText: 'Doctor name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: HBSpacing.md),
            TextFormField(
              controller: _specialtyController,
              enabled: !_isReschedule,
              decoration: const InputDecoration(labelText: 'Specialty'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: HBSpacing.md),
            TextFormField(
              controller: _hospitalController,
              enabled: !_isReschedule,
              decoration: const InputDecoration(labelText: 'Hospital / clinic'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: HBSpacing.md),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_isReschedule ? 'New date & time' : 'Date & time'),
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
              DropdownButtonFormField<AppointmentNotifyLeadTime>(
                value: _leadTime,
                decoration: const InputDecoration(labelText: 'Remind me'),
                items: AppointmentNotifyLeadTime.values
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
                  : Text(
                      _isReschedule ? 'Confirm new time' : 'Book appointment',
                    ),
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
      firstDate: DateTime.now(),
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

    final controller = ref.read(appointmentListProvider.notifier);

    if (_isReschedule) {
      await controller.reschedule(widget.existing!.id, _dateTime);
    } else {
      await controller.createAppointment(
        Appointment(
          id: '',
          doctorName: _doctorController.text.trim(),
          specialty: _specialtyController.text.trim(),
          hospitalName: _hospitalController.text.trim(),
          dateTime: _dateTime,
          notifyEnabled: _notifyEnabled,
          notifyLeadTime: _notifyEnabled ? _leadTime : null,
        ),
      );
    }

    if (mounted) Navigator.pop(context);
  }
}
