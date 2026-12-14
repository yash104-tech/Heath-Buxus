import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../application/medical_visit_providers.dart';
import '../../domain/visit_models.dart';
import 'add_edit_visit_screen.dart';
import 'visit_detail_screen.dart';

/// Entry point for the Medical Visits module. Not yet wired into
/// go_router/bottom-nav — push with
/// `Navigator.push(context, MaterialPageRoute(builder: (_) => const MedicalVisitsScreen()))`
/// until central route integration lands.
class MedicalVisitsScreen extends ConsumerWidget {
  const MedicalVisitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visits = ref.watch(medicalVisitListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Visits'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.lg),
            child: HBDemoDataBadge(),
          ),
        ],
      ),
      body: HBAsyncValueView<List<MedicalVisit>>(
        value: visits,
        onRetry: () => ref.read(medicalVisitListProvider.notifier).refresh(),
        data: (list) {
          if (list.isEmpty) {
            return const HBEmptyState(
              icon: Icons.event_note_outlined,
              title: 'No visits yet',
              message: 'Log a past visit or plan for an upcoming one.',
            );
          }
          final upcoming = list.where((v) => v.isUpcoming).toList()
            ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
          final past = list.where((v) => !v.isUpcoming).toList()
            ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

          return ListView(
            padding: const EdgeInsets.all(HBSpacing.lg),
            children: [
              if (upcoming.isNotEmpty) ...[
                Text(
                  'Upcoming',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: HBSpacing.sm),
                ...upcoming.map((v) => _VisitTile(visit: v)),
                const SizedBox(height: HBSpacing.lg),
              ],
              if (past.isNotEmpty) ...[
                Text('Past', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: HBSpacing.sm),
                ...past.map((v) => _VisitTile(visit: v)),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditVisitScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _VisitTile extends StatelessWidget {
  const _VisitTile({required this.visit});

  final MedicalVisit visit;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: HBSpacing.sm),
      child: ListTile(
        leading: const Icon(Icons.medical_services_outlined),
        title: Text('${visit.doctorName} · ${visit.specialty}'),
        subtitle: Text(
          '${visit.hospitalName}\n${visit.dateTime.day}/${visit.dateTime.month}/${visit.dateTime.year}',
        ),
        isThreeLine: true,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VisitDetailScreen(visitId: visit.id),
          ),
        ),
      ),
    );
  }
}
