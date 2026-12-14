import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../application/medication_providers.dart';
import '../../domain/medication_models.dart';
import 'add_edit_medication_screen.dart';

/// Entry point for the Medications module. Not yet wired into
/// go_router/bottom-nav — push with
/// `Navigator.push(context, MaterialPageRoute(builder: (_) => const MedicationsScreen()))`
/// until central route integration lands.
class MedicationsScreen extends ConsumerWidget {
  const MedicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medications = ref.watch(medicationListProvider);
    final adherence = ref.watch(adherenceLogProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medications'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.lg),
            child: HBDemoDataBadge(),
          ),
        ],
      ),
      body: HBAsyncValueView<List<Medication>>(
        value: medications,
        onRetry: () => ref.read(medicationListProvider.notifier).refresh(),
        data: (list) {
          if (list.isEmpty) {
            return const HBEmptyState(
              icon: Icons.medication_outlined,
              title: 'No medications yet',
              message: 'Add a medicine to start getting reminders.',
            );
          }

          final todaysReminders = <_ReminderSlot>[];
          final now = DateTime.now();
          for (final med in list) {
            for (final t in med.reminderTimes) {
              final scheduled = DateTime(
                now.year,
                now.month,
                now.day,
                t.hour,
                t.minute,
              );
              final status = adherence
                  .where(
                    (e) =>
                        e.medicationId == med.id &&
                        e.scheduledTime.day == scheduled.day &&
                        e.scheduledTime.hour == t.hour &&
                        e.scheduledTime.minute == t.minute,
                  )
                  .map((e) => e.status)
                  .firstOrElse(AdherenceStatus.pending);
              todaysReminders.add(_ReminderSlot(med, scheduled, status));
            }
          }
          todaysReminders.sort((a, b) => a.time.compareTo(b.time));

          return ListView(
            padding: const EdgeInsets.all(HBSpacing.lg),
            children: [
              Text(
                "Today's reminders",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: HBSpacing.sm),
              if (todaysReminders.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: HBSpacing.md),
                  child: Text('No reminders scheduled for today.'),
                )
              else
                ...todaysReminders.map((r) => _ReminderTile(slot: r)),
              const SizedBox(height: HBSpacing.xl),
              Text(
                'All medications',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: HBSpacing.sm),
              ...list.map((m) => _MedicationTile(medication: m)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditMedicationScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ReminderSlot {
  _ReminderSlot(this.medication, this.time, this.status);
  final Medication medication;
  final DateTime time;
  final AdherenceStatus status;
}

class _ReminderTile extends ConsumerWidget {
  const _ReminderTile({required this.slot});

  final _ReminderSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taken = slot.status == AdherenceStatus.taken;
    final skipped = slot.status == AdherenceStatus.skipped;

    return Card(
      margin: const EdgeInsets.only(bottom: HBSpacing.sm),
      child: ListTile(
        leading: Icon(_iconFor(slot.medication.type)),
        title: Text('${slot.medication.name} · ${slot.medication.doseAmount}'),
        subtitle: Text(
          '${slot.time.hour.toString().padLeft(2, '0')}:'
          '${slot.time.minute.toString().padLeft(2, '0')}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                Icons.check_circle,
                color: taken ? HBColors.success : null,
              ),
              onPressed: () => ref
                  .read(adherenceLogProvider.notifier)
                  .markTaken(slot.medication.id, slot.time),
            ),
            IconButton(
              icon: Icon(Icons.cancel, color: skipped ? HBColors.danger : null),
              onPressed: () => ref
                  .read(adherenceLogProvider.notifier)
                  .markSkipped(slot.medication.id, slot.time),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(MedicineType type) => switch (type) {
    MedicineType.tablet => Icons.medication_outlined,
    MedicineType.inhaler => Icons.air_outlined,
    MedicineType.dropper => Icons.water_drop_outlined,
    MedicineType.liquid => Icons.local_drink_outlined,
    MedicineType.powder => Icons.grain_outlined,
  };
}

class _MedicationTile extends ConsumerWidget {
  const _MedicationTile({required this.medication});

  final Medication medication;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final refillDue = medication.refillDueWithin(5);

    return Card(
      margin: const EdgeInsets.only(bottom: HBSpacing.sm),
      child: ListTile(
        title: Text(medication.name),
        subtitle: Text(
          '${medication.type.label} · ${medication.doseAmount} · '
          '${medication.timesPerDay}x/day · ${medication.daysRemaining} days left'
          '${refillDue ? ' · Refill soon' : ''}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditMedicationScreen(existing: medication),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final confirmed = await showHBConfirmDialog(
                  context,
                  title: 'Delete ${medication.name}?',
                  message: 'Its reminders will be cancelled.',
                  confirmLabel: 'Delete',
                  destructive: true,
                );
                if (confirmed) {
                  await ref
                      .read(medicationListProvider.notifier)
                      .deleteMedication(medication.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

extension _FirstOrElse<T> on Iterable<T> {
  T firstOrElse(T fallback) => isEmpty ? fallback : first;
}
