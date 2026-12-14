import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../shared/models/health_profile.dart';
import '../../../../shared/services/profile_service.dart';
import '../../application/personal_health_providers.dart';
import '../../domain/conditions_models.dart';

/// Conditions, allergies, habits and (conditionally) menstrual tracking,
/// per Information Design §2.3. Organized as tabs rather than one long
/// scroll since each sub-section has its own add flow.
class ConditionsScreen extends ConsumerWidget {
  const ConditionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFemale = ref.watch(currentProfileProvider).gender == Gender.female;

    return DefaultTabController(
      length: isFemale ? 5 : 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Conditions'),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              const Tab(text: 'Conditions'),
              const Tab(text: 'Family History'),
              const Tab(text: 'Allergies'),
              const Tab(text: 'Habits'),
              if (isFemale) const Tab(text: 'Menstrual'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            const _ConditionsTab(),
            const _FamilyHistoryTab(),
            const _AllergiesTab(),
            const _HabitsTab(),
            if (isFemale) const _MenstrualTab(),
          ],
        ),
      ),
    );
  }
}

class _ConditionsTab extends ConsumerWidget {
  const _ConditionsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conditions = ref.watch(conditionsControllerProvider);
    return Scaffold(
      body: HBAsyncValueView(
        value: conditions,
        onRetry: () => ref.invalidate(conditionsControllerProvider),
        data: (list) => list.isEmpty
            ? const HBEmptyState(
                icon: Icons.medical_information_outlined,
                title: 'No known conditions recorded',
              )
            : ListView.builder(
                padding: const EdgeInsets.all(HBSpacing.lg),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final c = list[i];
                  return Card(
                    child: ListTile(
                      title: Text(c.name),
                      subtitle: c.documentRef != null
                          ? Text(c.documentRef!)
                          : null,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final ok = await showHBConfirmDialog(
                            context,
                            title: 'Remove condition?',
                            message:
                                'Remove "${c.name}" from your known conditions.',
                            destructive: true,
                          );
                          if (ok) {
                            // ignore: use_build_context_synchronously
                            await ref
                                .read(conditionsControllerProvider.notifier)
                                .delete(c.id);
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddConditionSheet(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddConditionSheet(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: HBSpacing.lg,
          right: HBSpacing.lg,
          top: HBSpacing.lg,
          bottom: MediaQuery.of(context).viewInsets.bottom + HBSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Add known condition',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: HBSpacing.md),
            TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: 'Condition name'),
              autofocus: true,
            ),
            const SizedBox(height: HBSpacing.lg),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.trim().isEmpty) return;
                await ref
                    .read(conditionsControllerProvider.notifier)
                    .add(
                      MedicalCondition(id: '', name: controller.text.trim()),
                    );
                // ignore: use_build_context_synchronously
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FamilyHistoryTab extends ConsumerWidget {
  const _FamilyHistoryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(familyHistoryControllerProvider);
    return Scaffold(
      body: HBAsyncValueView(
        value: history,
        onRetry: () => ref.invalidate(familyHistoryControllerProvider),
        data: (list) => list.isEmpty
            ? const HBEmptyState(
                icon: Icons.family_restroom_outlined,
                title: 'No family history recorded',
              )
            : ListView.builder(
                padding: const EdgeInsets.all(HBSpacing.lg),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final h = list[i];
                  return Card(
                    child: ListTile(
                      title: Text(h.condition),
                      subtitle: Text(h.relationship),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final ok = await showHBConfirmDialog(
                            context,
                            title: 'Remove entry?',
                            message:
                                'Remove "${h.condition}" from family history.',
                            destructive: true,
                          );
                          if (ok) {
                            // ignore: use_build_context_synchronously
                            await ref
                                .read(familyHistoryControllerProvider.notifier)
                                .delete(h.id);
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSheet(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddSheet(BuildContext context, WidgetRef ref) {
    final condition = TextEditingController();
    final relationship = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: HBSpacing.lg,
          right: HBSpacing.lg,
          top: HBSpacing.lg,
          bottom: MediaQuery.of(context).viewInsets.bottom + HBSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Add family history',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: HBSpacing.md),
            TextField(
              controller: condition,
              decoration: const InputDecoration(labelText: 'Condition'),
            ),
            const SizedBox(height: HBSpacing.md),
            TextField(
              controller: relationship,
              decoration: const InputDecoration(
                labelText: 'Relationship (e.g. Father)',
              ),
            ),
            const SizedBox(height: HBSpacing.lg),
            ElevatedButton(
              onPressed: () async {
                if (condition.text.trim().isEmpty ||
                    relationship.text.trim().isEmpty)
                  return;
                await ref
                    .read(familyHistoryControllerProvider.notifier)
                    .add(
                      FamilyMedicalHistoryEntry(
                        id: '',
                        condition: condition.text.trim(),
                        relationship: relationship.text.trim(),
                      ),
                    );
                // ignore: use_build_context_synchronously
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllergiesTab extends ConsumerWidget {
  const _AllergiesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allergies = ref.watch(allergiesControllerProvider);
    return Scaffold(
      body: HBAsyncValueView(
        value: allergies,
        onRetry: () => ref.invalidate(allergiesControllerProvider),
        data: (list) => list.isEmpty
            ? const HBEmptyState(
                icon: Icons.warning_amber_outlined,
                title: 'No allergies recorded',
              )
            : ListView.builder(
                padding: const EdgeInsets.all(HBSpacing.lg),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final a = list[i];
                  return Card(
                    child: ListTile(
                      title: Text(a.allergen),
                      subtitle: Text(
                        '${a.type.label} • ${a.severity.label}'
                        '${a.observedSince != null ? ' • since ${a.observedSince}' : ''}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final ok = await showHBConfirmDialog(
                            context,
                            title: 'Remove allergy?',
                            message:
                                'Remove "${a.allergen}" from your recorded allergies.',
                            destructive: true,
                          );
                          if (ok) {
                            // ignore: use_build_context_synchronously
                            await ref
                                .read(allergiesControllerProvider.notifier)
                                .delete(a.id);
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddAllergySheet(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddAllergySheet(BuildContext context, WidgetRef ref) {
    final allergen = TextEditingController();
    final symptoms = TextEditingController();
    final since = TextEditingController();
    var type = AllergenType.food;
    var severity = AllergySeverity.mild;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
            left: HBSpacing.lg,
            right: HBSpacing.lg,
            top: HBSpacing.lg,
            bottom: MediaQuery.of(context).viewInsets.bottom + HBSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add allergy',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: HBSpacing.md),
              TextField(
                controller: allergen,
                decoration: const InputDecoration(labelText: 'Allergen'),
              ),
              const SizedBox(height: HBSpacing.md),
              DropdownButtonFormField<AllergenType>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: AllergenType.values
                    .map(
                      (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => type = v ?? type),
              ),
              const SizedBox(height: HBSpacing.md),
              DropdownButtonFormField<AllergySeverity>(
                initialValue: severity,
                decoration: const InputDecoration(labelText: 'Severity'),
                items: AllergySeverity.values
                    .map(
                      (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => severity = v ?? severity),
              ),
              const SizedBox(height: HBSpacing.md),
              TextField(
                controller: symptoms,
                decoration: const InputDecoration(labelText: 'Symptoms'),
              ),
              const SizedBox(height: HBSpacing.md),
              TextField(
                controller: since,
                decoration: const InputDecoration(
                  labelText: 'Observed since (e.g. 3 years)',
                ),
              ),
              const SizedBox(height: HBSpacing.lg),
              ElevatedButton(
                onPressed: () async {
                  if (allergen.text.trim().isEmpty) return;
                  await ref
                      .read(allergiesControllerProvider.notifier)
                      .add(
                        Allergy(
                          id: '',
                          allergen: allergen.text.trim(),
                          type: type,
                          severity: severity,
                          symptoms: symptoms.text.trim().isEmpty
                              ? null
                              : symptoms.text.trim(),
                          observedSince: since.text.trim().isEmpty
                              ? null
                              : since.text.trim(),
                        ),
                      );
                  // ignore: use_build_context_synchronously
                  Navigator.of(context).pop();
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HabitsTab extends ConsumerWidget {
  const _HabitsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsControllerProvider);
    return Scaffold(
      body: HBAsyncValueView(
        value: habits,
        onRetry: () => ref.invalidate(habitsControllerProvider),
        data: (list) => list.isEmpty
            ? const HBEmptyState(
                icon: Icons.smoke_free_outlined,
                title: 'No habits recorded',
              )
            : ListView.builder(
                padding: const EdgeInsets.all(HBSpacing.lg),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final h = list[i];
                  return Card(
                    child: ListTile(
                      title: Text(h.type.label),
                      subtitle: Text(
                        '${h.quantityPerDay.toStringAsFixed(0)} ${h.type.quantityUnit}'
                        '${h.sinceDescription != null ? ' • since ${h.sinceDescription}' : ''}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final ok = await showHBConfirmDialog(
                            context,
                            title: 'Remove habit?',
                            message:
                                'Remove "${h.type.label}" from your recorded habits.',
                            destructive: true,
                          );
                          if (ok) {
                            // ignore: use_build_context_synchronously
                            await ref
                                .read(habitsControllerProvider.notifier)
                                .delete(h.id);
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddHabitSheet(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddHabitSheet(BuildContext context, WidgetRef ref) {
    final quantity = TextEditingController();
    final since = TextEditingController();
    var type = HabitType.smoking;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
            left: HBSpacing.lg,
            right: HBSpacing.lg,
            top: HBSpacing.lg,
            bottom: MediaQuery.of(context).viewInsets.bottom + HBSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add habit', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: HBSpacing.md),
              DropdownButtonFormField<HabitType>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: HabitType.values
                    .map(
                      (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => type = v ?? type),
              ),
              const SizedBox(height: HBSpacing.md),
              TextField(
                controller: quantity,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Quantity (${type.quantityUnit})',
                ),
              ),
              const SizedBox(height: HBSpacing.md),
              TextField(
                controller: since,
                decoration: const InputDecoration(
                  labelText: 'Since (e.g. 5 years)',
                ),
              ),
              const SizedBox(height: HBSpacing.lg),
              ElevatedButton(
                onPressed: () async {
                  final qty = double.tryParse(quantity.text.trim());
                  if (qty == null) return;
                  await ref
                      .read(habitsControllerProvider.notifier)
                      .add(
                        Habit(
                          id: '',
                          type: type,
                          quantityPerDay: qty,
                          sinceDescription: since.text.trim().isEmpty
                              ? null
                              : since.text.trim(),
                        ),
                      );
                  // ignore: use_build_context_synchronously
                  Navigator.of(context).pop();
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenstrualTab extends ConsumerStatefulWidget {
  const _MenstrualTab();

  @override
  ConsumerState<_MenstrualTab> createState() => _MenstrualTabState();
}

class _MenstrualTabState extends ConsumerState<_MenstrualTab> {
  @override
  Widget build(BuildContext context) {
    final info = ref.watch(menstrualInfoControllerProvider);
    return HBAsyncValueView(
      value: info,
      onRetry: () => ref.invalidate(menstrualInfoControllerProvider),
      data: (current) => _MenstrualForm(initial: current),
    );
  }
}

class _MenstrualForm extends ConsumerStatefulWidget {
  const _MenstrualForm({required this.initial});
  final MenstrualInfo? initial;

  @override
  ConsumerState<_MenstrualForm> createState() => _MenstrualFormState();
}

class _MenstrualFormState extends ConsumerState<_MenstrualForm> {
  bool? _periodsRegular;
  bool? _menopause;
  final _menopauseAge = TextEditingController();
  DateTime? _lmp;

  @override
  void initState() {
    super.initState();
    _periodsRegular = widget.initial?.periodsRegular;
    _menopause = widget.initial?.menopause;
    _menopauseAge.text = widget.initial?.menopauseAge?.toString() ?? '';
    _lmp = widget.initial?.lastMenstrualPeriod;
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(HBSpacing.lg),
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Periods regular'),
          value: _periodsRegular ?? false,
          onChanged: (v) => setState(() => _periodsRegular = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Menopause'),
          value: _menopause ?? false,
          onChanged: (v) => setState(() => _menopause = v),
        ),
        if (_menopause == true)
          TextField(
            controller: _menopauseAge,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Age at menopause'),
          ),
        const SizedBox(height: HBSpacing.md),
        OutlinedButton.icon(
          icon: const Icon(Icons.calendar_today_outlined),
          label: Text(
            _lmp == null
                ? 'Last menstrual period'
                : '${_lmp!.day}/${_lmp!.month}/${_lmp!.year}',
          ),
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _lmp ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime.now(),
            );
            if (picked != null) setState(() => _lmp = picked);
          },
        ),
        const SizedBox(height: HBSpacing.lg),
        ElevatedButton(
          onPressed: () {
            ref
                .read(menstrualInfoControllerProvider.notifier)
                .updateInfo(
                  MenstrualInfo(
                    periodsRegular: _periodsRegular,
                    menopause: _menopause,
                    menopauseAge: int.tryParse(_menopauseAge.text.trim()),
                    lastMenstrualPeriod: _lmp,
                  ),
                );
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Saved')));
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
