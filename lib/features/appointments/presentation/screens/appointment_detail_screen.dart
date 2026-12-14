import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/section_card.dart';
import '../../application/appointment_providers.dart';
import '../../domain/appointment_models.dart';
import 'add_edit_appointment_screen.dart';

class AppointmentDetailScreen extends ConsumerWidget {
  const AppointmentDetailScreen({super.key, required this.appointmentId});

  final String appointmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(appointmentListProvider).valueOrNull ?? [];
    final matches = list.where((a) => a.id == appointmentId);
    final appointment = matches.isEmpty ? null : matches.first;

    if (appointment == null) {
      return const Scaffold(body: Center(child: Text('Appointment not found')));
    }

    final canAct =
        appointment.status == AppointmentStatus.scheduled ||
        appointment.status == AppointmentStatus.rescheduled;

    return Scaffold(
      appBar: AppBar(title: const Text('Appointment')),
      body: ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          HBSectionCard(
            title: '${appointment.doctorName} · ${appointment.specialty}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(appointment.hospitalName),
                const SizedBox(height: HBSpacing.sm),
                Text(
                  '${appointment.dateTime.day}/${appointment.dateTime.month}/'
                  '${appointment.dateTime.year} at '
                  '${appointment.dateTime.hour.toString().padLeft(2, '0')}:'
                  '${appointment.dateTime.minute.toString().padLeft(2, '0')}',
                ),
                const SizedBox(height: HBSpacing.sm),
                Text('Status: ${appointment.status.name}'),
                if (appointment.cancellationReason != null) ...[
                  const SizedBox(height: HBSpacing.sm),
                  Text(
                    'Cancellation reason: ${appointment.cancellationReason}',
                  ),
                ],
              ],
            ),
          ),
          if (appointment.rescheduleHistory.isNotEmpty) ...[
            const SizedBox(height: HBSpacing.lg),
            HBSectionCard(
              title: 'Reschedule history',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: appointment.rescheduleHistory
                    .map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: HBSpacing.xs),
                        child: Text(
                          'From ${e.fromDateTime.day}/${e.fromDateTime.month} '
                          'to ${e.toDateTime.day}/${e.toDateTime.month}'
                          '${e.reason != null ? ' — ${e.reason}' : ''}',
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
          if (canAct) ...[
            const SizedBox(height: HBSpacing.xl),
            OutlinedButton.icon(
              icon: const Icon(Icons.edit_calendar_outlined),
              label: const Text('Reschedule'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AddEditAppointmentScreen(existing: appointment),
                ),
              ),
            ),
            const SizedBox(height: HBSpacing.sm),
            OutlinedButton.icon(
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancel appointment'),
              onPressed: () => _cancel(context, ref, appointment),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    Appointment appointment,
  ) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel appointment'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(labelText: 'Reason'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Back'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel appointment'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final reallyConfirmed = await showHBConfirmDialog(
      context,
      title: 'Are you sure?',
      message: 'This appointment will be marked as cancelled.',
      confirmLabel: 'Yes, cancel',
      destructive: true,
    );
    if (!reallyConfirmed) return;

    await ref
        .read(appointmentListProvider.notifier)
        .cancel(
          appointment.id,
          reason: reasonController.text.trim().isEmpty
              ? 'No reason given'
              : reasonController.text.trim(),
        );
  }
}
