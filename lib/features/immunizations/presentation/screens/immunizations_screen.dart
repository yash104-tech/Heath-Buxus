import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../application/immunization_providers.dart';
import '../../domain/immunization_models.dart';
import 'add_edit_immunization_screen.dart';

class ImmunizationsScreen extends ConsumerWidget {
  const ImmunizationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(immunizationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Immunizations'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.lg),
            child: HBDemoDataBadge(),
          ),
        ],
      ),
      body: HBAsyncValueView(
        value: records,
        onRetry: () => ref.invalidate(immunizationsProvider),
        data: (list) {
          if (list.isEmpty) {
            return HBEmptyState(
              icon: Icons.vaccines_outlined,
              title: 'No immunization records yet',
              actionLabel: 'Add record',
              onAction: () => _openAdd(context),
            );
          }

          final now = DateTime.now();
          final upcoming =
              list
                  .where(
                    (r) =>
                        r.reminderEnabled &&
                        r.nextDoseDate != null &&
                        r.nextDoseDate!.isAfter(now),
                  )
                  .toList()
                ..sort((a, b) => a.nextDoseDate!.compareTo(b.nextDoseDate!));

          return ListView(
            padding: const EdgeInsets.all(HBSpacing.lg),
            children: [
              if (upcoming.isNotEmpty) ...[
                Text(
                  'Upcoming reminders',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: HBSpacing.sm),
                ...upcoming.map((r) => _ImmunizationTile(record: r)),
                const SizedBox(height: HBSpacing.xl),
              ],
              Text(
                'All records',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: HBSpacing.sm),
              ...list.map((r) => _ImmunizationTile(record: r)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAdd(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openAdd(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddEditImmunizationScreen()),
    );
  }
}

class _ImmunizationTile extends ConsumerWidget {
  const _ImmunizationTile({required this.record});

  final ImmunizationRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        leading: Icon(
          record.administered
              ? Icons.check_circle_outline
              : Icons.schedule_outlined,
          color: record.administered
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.secondary,
        ),
        title: Text('${record.vaccineName} — ${record.doseLabel}'),
        subtitle: Text(
          record.administered
              ? 'Given ${_fmt(record.administrationDate)}${record.provider != null ? ' at ${record.provider}' : ''}'
              : 'Next dose due ${_fmt(record.nextDoseDate)}',
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AddEditImmunizationScreen(existing: record),
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () async {
            final confirmed = await showHBConfirmDialog(
              context,
              title: 'Delete record?',
              message: 'This immunization record will be permanently removed.',
              confirmLabel: 'Delete',
              destructive: true,
            );
            if (confirmed) {
              // ignore: use_build_context_synchronously
              ref
                  .read(immunizationControllerProvider.notifier)
                  .delete(record.id);
            }
          },
        ),
      ),
    );
  }

  String _fmt(DateTime? d) => d == null ? '—' : '${d.day}/${d.month}/${d.year}';
}
