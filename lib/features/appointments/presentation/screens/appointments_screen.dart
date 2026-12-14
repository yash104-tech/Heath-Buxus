import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/shadow_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../app/theme/typography_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/staggered_fade_in.dart';
import '../../application/appointment_providers.dart';
import '../../domain/appointment_models.dart';
import 'add_edit_appointment_screen.dart';
import 'appointment_detail_screen.dart';

const _monthNames = [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MAY',
  'JUN',
  'JUL',
  'AUG',
  'SEP',
  'OCT',
  'NOV',
  'DEC',
];

/// Entry point for the Appointments module. Not yet wired into
/// go_router/bottom-nav — push with
/// `Navigator.push(context, MaterialPageRoute(builder: (_) => const AppointmentsScreen()))`
/// until central route integration lands.
class AppointmentsScreen extends ConsumerWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appointments = ref.watch(appointmentListProvider);

    return Scaffold(
      backgroundColor: HBColors.background,
      appBar: AppBar(
        title: const Text('Appointments'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.lg),
            child: HBDemoDataBadge(),
          ),
        ],
      ),
      body: HBAsyncValueView<List<Appointment>>(
        value: appointments,
        onRetry: () => ref.read(appointmentListProvider.notifier).refresh(),
        data: (list) {
          if (list.isEmpty) {
            return const HBEmptyState(
              icon: Icons.event_available_rounded,
              title: 'No appointments yet',
              message: 'Book an appointment to see it here.',
            );
          }
          final upcoming = list.where((a) => a.isUpcoming).toList()
            ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
          final history = list.where((a) => !a.isUpcoming).toList()
            ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

          var itemIndex = 0;

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              HBSpacing.lg,
              HBSpacing.lg,
              HBSpacing.lg,
              96,
            ),
            children: [
              if (upcoming.isNotEmpty) ...[
                _SectionLabel(
                  label: 'Upcoming',
                  icon: Icons.upcoming_rounded,
                  color: HBColors.primary,
                ),
                const SizedBox(height: HBSpacing.sm),
                for (final a in upcoming)
                  HBStaggerFadeIn(
                    index: itemIndex++,
                    child: _AppointmentCard(appointment: a),
                  ),
                const SizedBox(height: HBSpacing.lg),
              ],
              if (history.isNotEmpty) ...[
                _SectionLabel(
                  label: 'History',
                  icon: Icons.history_rounded,
                  color: HBColors.textSecondary,
                ),
                const SizedBox(height: HBSpacing.sm),
                for (final a in history)
                  HBStaggerFadeIn(
                    index: itemIndex++,
                    child: _AppointmentCard(appointment: a),
                  ),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditAppointmentScreen()),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: HBSpacing.xs),
        Text(
          label,
          style: HBTypography.labelMedium.copyWith(
            color: color,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _AppointmentCard extends StatefulWidget {
  const _AppointmentCard({required this.appointment});

  final Appointment appointment;

  @override
  State<_AppointmentCard> createState() => _AppointmentCardState();
}

class _AppointmentCardState extends State<_AppointmentCard> {
  bool _pressed = false;

  ({Color color, IconData icon, String label}) _status() {
    switch (widget.appointment.status) {
      case AppointmentStatus.scheduled:
        return (color: HBColors.success, icon: Icons.check_circle_rounded, label: 'Scheduled');
      case AppointmentStatus.completed:
        return (color: HBColors.textSecondary, icon: Icons.task_alt_rounded, label: 'Completed');
      case AppointmentStatus.cancelled:
        return (color: HBColors.danger, icon: Icons.cancel_rounded, label: 'Cancelled');
      case AppointmentStatus.rescheduled:
        return (color: HBColors.warning, icon: Icons.update_rounded, label: 'Rescheduled');
    }
  }

  @override
  Widget build(BuildContext context) {
    final appointment = widget.appointment;
    final status = _status();
    final dt = appointment.dateTime;
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final timeLabel =
        '$hour12:${dt.minute.toString().padLeft(2, '0')} $period';

    return Padding(
      padding: const EdgeInsets.only(bottom: HBSpacing.sm),
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1,
        duration: HBMotion.instant,
        curve: HBMotion.curve,
        child: Material(
          color: HBColors.surface,
          borderRadius: BorderRadius.circular(HBRadius.lg),
          child: InkWell(
            borderRadius: BorderRadius.circular(HBRadius.lg),
            onHighlightChanged: (v) => setState(() => _pressed = v),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    AppointmentDetailScreen(appointmentId: appointment.id),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(HBSpacing.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(HBRadius.lg),
                border: Border.all(color: HBColors.surfaceBorder),
                boxShadow: HBShadows.card(),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 56,
                    decoration: BoxDecoration(
                      color: status.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(HBRadius.sm),
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _monthNames[dt.month - 1],
                          style: HBTypography.overline.copyWith(
                            color: status.color,
                          ),
                        ),
                        Text(
                          '${dt.day}',
                          style: HBTypography.headlineSmall.copyWith(
                            color: status.color,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: HBSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${appointment.doctorName} · ${appointment.specialty}',
                          style: HBTypography.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        const SizedBox(height: HBSpacing.xs),
                        Row(
                          children: [
                            Icon(
                              Icons.place_rounded,
                              size: 13,
                              color: HBColors.textDisabled,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                appointment.hospitalName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: HBTypography.caption.copyWith(
                                  color: HBColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: HBSpacing.sm),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 13,
                              color: HBColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              timeLabel,
                              style: HBTypography.labelMedium.copyWith(
                                color: HBColors.textSecondary,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: HBSpacing.sm,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: status.color.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(
                                  HBRadius.pill,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    status.icon,
                                    size: 12,
                                    color: status.color,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    status.label,
                                    style: HBTypography.caption.copyWith(
                                      color: status.color,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
