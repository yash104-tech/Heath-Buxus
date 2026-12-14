import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/shadow_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/staggered_fade_in.dart';
import '../../application/medical_records_providers.dart';
import '../../domain/medical_record_models.dart';
import 'add_edit_record_screen.dart';
import 'record_detail_screen.dart';

class MedicalRecordsScreen extends ConsumerWidget {
  const MedicalRecordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(filteredMedicalRecordsProvider);
    final typeFilter = ref.watch(recordsTypeFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Records'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.md),
            child: HBDemoDataBadge(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(HBSpacing.lg, HBSpacing.md, HBSpacing.lg, 0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Search by title or tag',
              ),
              onChanged: (v) => ref.read(recordsSearchQueryProvider.notifier).state = v,
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: HBSpacing.lg, vertical: HBSpacing.sm),
              children: [
                _FilterChip(
                  label: 'All',
                  selected: typeFilter == null,
                  onTap: () => ref.read(recordsTypeFilterProvider.notifier).state = null,
                ),
                for (final type in MedicalRecordType.values)
                  _FilterChip(
                    label: type.label,
                    selected: typeFilter == type,
                    onTap: () => ref.read(recordsTypeFilterProvider.notifier).state = type,
                  ),
              ],
            ),
          ),
          Expanded(
            child: HBAsyncValueView(
              value: records,
              onRetry: () => ref.read(medicalRecordsControllerProvider.notifier).refresh(),
              data: (list) {
                if (list.isEmpty) {
                  return const HBEmptyState(
                    icon: Icons.description_outlined,
                    title: 'No records found',
                    message: 'Try a different search or filter, or add a new record.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(HBSpacing.lg),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: HBSpacing.sm),
                  itemBuilder: (context, i) {
                    final record = list[i];
                    return HBStaggerFadeIn(
                      index: i,
                      child: _RecordCard(record: record),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddEditRecordScreen()),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.record});

  final MedicalRecord record;

  static ({IconData icon, Color color}) _style(MedicalRecordType type) {
    switch (type) {
      case MedicalRecordType.labReport:
        return (icon: Icons.biotech_rounded, color: HBColors.indigo500);
      case MedicalRecordType.prescription:
        return (icon: Icons.medication_rounded, color: HBColors.accent);
      case MedicalRecordType.dischargeSummary:
        return (icon: Icons.assignment_rounded, color: HBColors.teal700);
      case MedicalRecordType.scanOrImaging:
        return (icon: Icons.image_rounded, color: HBColors.primary);
      case MedicalRecordType.vaccinationCertificate:
        return (icon: Icons.vaccines_rounded, color: HBColors.green500);
      case MedicalRecordType.insuranceDocument:
        return (icon: Icons.shield_rounded, color: HBColors.amber700);
      case MedicalRecordType.other:
        return (icon: Icons.description_rounded, color: HBColors.neutral500);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = _style(record.type);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(HBRadius.lg),
        border: Border.all(color: theme.colorScheme.outline),
        boxShadow: HBShadows.card(),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(HBRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(HBRadius.lg),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => RecordDetailScreen(recordId: record.id)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(HBSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: style.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(HBRadius.sm),
                  ),
                  child: Icon(style.icon, color: style.color, size: 22),
                ),
                const SizedBox(width: HBSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.title,
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${record.type.label} • ${formatRecordDate(record.recordDate)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: HBSpacing.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
