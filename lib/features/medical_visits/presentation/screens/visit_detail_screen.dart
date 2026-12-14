import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/section_card.dart';
import '../../application/medical_visit_providers.dart';
import 'add_edit_visit_screen.dart';

class VisitDetailScreen extends ConsumerWidget {
  const VisitDetailScreen({super.key, required this.visitId});

  final String visitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visits = ref.watch(medicalVisitListProvider).valueOrNull ?? [];
    final matches = visits.where((v) => v.id == visitId);
    final visit = matches.isEmpty ? null : matches.first;

    if (visit == null) {
      return const Scaffold(body: Center(child: Text('Visit not found')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddEditVisitScreen(existing: visit),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final confirmed = await showHBConfirmDialog(
                context,
                title: 'Delete visit?',
                message: 'This cannot be undone.',
                confirmLabel: 'Delete',
                destructive: true,
              );
              if (confirmed) {
                await ref
                    .read(medicalVisitListProvider.notifier)
                    .deleteVisit(visit.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          HBSectionCard(
            title: '${visit.doctorName} · ${visit.specialty}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${visit.hospitalName}\n${visit.hospitalAddress ?? ''}'),
                const SizedBox(height: HBSpacing.sm),
                Text(
                  '${visit.dateTime.day}/${visit.dateTime.month}/${visit.dateTime.year} '
                  'at ${visit.dateTime.hour.toString().padLeft(2, '0')}:'
                  '${visit.dateTime.minute.toString().padLeft(2, '0')}',
                ),
              ],
            ),
          ),
          const SizedBox(height: HBSpacing.lg),
          if (visit.symptoms != null)
            HBSectionCard(title: 'Symptoms', child: Text(visit.symptoms!)),
          const SizedBox(height: HBSpacing.lg),
          if (visit.notes != null)
            HBSectionCard(title: 'Notes', child: Text(visit.notes!)),
          const SizedBox(height: HBSpacing.lg),
          HBSectionCard(
            title: 'Linked records',
            child: Text(
              visit.linkedRecordIds.isEmpty
                  ? 'No linked records'
                  : 'Linked records: ${visit.linkedRecordIds.length}',
            ),
          ),
        ],
      ),
    );
  }
}
