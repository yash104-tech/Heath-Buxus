import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../application/activity_providers.dart';
import '../../domain/activity_models.dart';

void showAddActivitySheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _AddActivitySheet(),
  );
}

class _AddActivitySheet extends ConsumerStatefulWidget {
  const _AddActivitySheet();

  @override
  ConsumerState<_AddActivitySheet> createState() => _AddActivitySheetState();
}

enum _EntryKind { habit, session, sleep, water }

class _AddActivitySheetState extends ConsumerState<_AddActivitySheet> {
  _EntryKind _kind = _EntryKind.session;
  ActivityCategory _category = ActivityCategory.aerobic;
  final _nameController = TextEditingController();
  final _durationController = TextEditingController(text: '30');
  final _daysPerWeekController = TextEditingController(text: '3');
  final _sinceMonthsController = TextEditingController(text: '1');
  final _hoursController = TextEditingController(text: '7.5');
  final _mlController = TextEditingController(text: '2000');

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _daysPerWeekController.dispose();
    _sinceMonthsController.dispose();
    _hoursController.dispose();
    _mlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: HBSpacing.xl,
        right: HBSpacing.xl,
        top: HBSpacing.xl,
        bottom: MediaQuery.of(context).viewInsets.bottom + HBSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SegmentedButton<_EntryKind>(
              segments: const [
                ButtonSegment(
                  value: _EntryKind.session,
                  label: Text('Session'),
                ),
                ButtonSegment(value: _EntryKind.habit, label: Text('Habit')),
                ButtonSegment(value: _EntryKind.sleep, label: Text('Sleep')),
                ButtonSegment(value: _EntryKind.water, label: Text('Water')),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
            const SizedBox(height: HBSpacing.lg),
            ..._fieldsFor(_kind),
            const SizedBox(height: HBSpacing.xl),
            ElevatedButton(onPressed: _onSave, child: const Text('Save')),
          ],
        ),
      ),
    );
  }

  List<Widget> _fieldsFor(_EntryKind kind) {
    switch (kind) {
      case _EntryKind.session:
      case _EntryKind.habit:
        return [
          DropdownButtonFormField<ActivityCategory>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: ActivityCategory.values
                .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                .toList(),
            onChanged: (v) => setState(() => _category = v ?? _category),
          ),
          const SizedBox(height: HBSpacing.md),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Activity name'),
          ),
          const SizedBox(height: HBSpacing.md),
          if (kind == _EntryKind.session)
            TextField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Duration (minutes)',
              ),
            )
          else ...[
            TextField(
              controller: _daysPerWeekController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Days per week'),
            ),
            const SizedBox(height: HBSpacing.md),
            TextField(
              controller: _sinceMonthsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Since (months)'),
            ),
          ],
        ];
      case _EntryKind.sleep:
        return [
          TextField(
            controller: _hoursController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Hours slept'),
          ),
        ];
      case _EntryKind.water:
        return [
          TextField(
            controller: _mlController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Water intake (ml)'),
          ),
        ];
    }
  }

  Future<void> _onSave() async {
    final controller = ref.read(activityControllerProvider);
    switch (_kind) {
      case _EntryKind.session:
        await controller.addLogEntry(
          ActivityLogEntry(
            id: '',
            category: _category,
            name: _nameController.text.trim().isEmpty
                ? _category.label
                : _nameController.text.trim(),
            date: DateTime.now(),
            durationMinutes: int.tryParse(_durationController.text) ?? 30,
          ),
        );
        break;
      case _EntryKind.habit:
        await controller.addHabit(
          ActivityHabit(
            id: '',
            category: _category,
            name: _nameController.text.trim().isEmpty
                ? _category.label
                : _nameController.text.trim(),
            daysPerWeek: int.tryParse(_daysPerWeekController.text) ?? 3,
            sinceMonths: int.tryParse(_sinceMonthsController.text) ?? 1,
          ),
        );
        break;
      case _EntryKind.sleep:
        await controller.addSleepEntry(
          SleepLogEntry(
            id: '',
            date: DateTime.now(),
            hours: double.tryParse(_hoursController.text) ?? 7,
          ),
        );
        break;
      case _EntryKind.water:
        await controller.addWaterEntry(
          WaterIntakeEntry(
            id: '',
            date: DateTime.now(),
            milliliters: int.tryParse(_mlController.text) ?? 2000,
          ),
        );
        break;
    }
    if (mounted) Navigator.of(context).pop();
  }
}
