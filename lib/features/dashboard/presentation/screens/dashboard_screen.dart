import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/shadow_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../app/theme/typography_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/staggered_fade_in.dart';
import '../../../../shared/services/profile_service.dart';
import '../../../appointments/application/appointment_providers.dart';
import '../../../appointments/domain/appointment_models.dart';
import '../../../medications/application/medication_providers.dart';
import '../../../notifications/application/notification_providers.dart';
import '../../../notifications/presentation/screens/notification_center_screen.dart';
import '../../../personal_health/application/personal_health_providers.dart';
import '../../../personal_health/domain/vital_classifiers.dart';
import '../../../personal_health/domain/vitals_models.dart';

/// Home tab: aggregates a quick snapshot from other modules (next
/// appointment, today's medications, unread notifications) with shortcuts
/// into the rest of the app. All data shown is demo/mock data.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    final appointments = ref.watch(appointmentListProvider);
    final medications = ref.watch(medicationListProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);
    final vitals = ref.watch(vitalsControllerProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _HeroGreeting(
              greeting: _greeting(),
              firstName: profile.firstName,
              unreadCount: unreadCount,
              medicationCount: medications.valueOrNull?.length,
              vitals: vitals.valueOrNull,
              onBell: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationCenterScreen()),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              HBSpacing.lg,
              HBSpacing.lg,
              HBSpacing.lg,
              HBSpacing.xxl,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const HBDemoDataBadge(),
                const SizedBox(height: HBSpacing.lg),
                HBStaggerFadeIn(
                  index: 0,
                  child: HBSectionCard(
                    title: 'Next appointment',
                    icon: Icons.event_rounded,
                    onTap: () => context.go(HBRoute.more),
                    child: HBAsyncValueView(
                      value: appointments,
                      skeletonItemCount: 1,
                      data: (list) {
                        final upcoming = list
                            .where(
                              (a) =>
                                  a.status == AppointmentStatus.scheduled &&
                                  a.dateTime.isAfter(DateTime.now()),
                            )
                            .toList()
                          ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
                        if (upcoming.isEmpty) {
                          return Text(
                            'No upcoming appointments.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          );
                        }
                        final next = upcoming.first;
                        return Text(
                          'Dr. ${next.doctorName} • ${next.specialty}\n'
                          '${next.hospitalName}\n'
                          '${next.dateTime.day}/${next.dateTime.month}/${next.dateTime.year} '
                          'at ${next.dateTime.hour.toString().padLeft(2, '0')}:'
                          '${next.dateTime.minute.toString().padLeft(2, '0')}',
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: HBSpacing.lg),
                HBStaggerFadeIn(
                  index: 1,
                  child: HBSectionCard(
                    title: "Today's medications",
                    icon: Icons.medication_rounded,
                    iconColor: HBColors.accent,
                    onTap: () => context.go(HBRoute.more),
                    child: HBAsyncValueView(
                      value: medications,
                      skeletonItemCount: 1,
                      data: (list) {
                        if (list.isEmpty) {
                          return Text(
                            'No medications tracked.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final m in list.take(3))
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Text(
                                  '${m.name} • ${m.doseAmount} • ${m.timesPerDay}x/day',
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: HBSpacing.xl),
                Text('Explore', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: HBSpacing.md),
                HBStaggerFadeIn(
                  index: 2,
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: HBSpacing.md,
                    crossAxisSpacing: HBSpacing.md,
                    childAspectRatio: 2.4,
                    children: [
                      _QuickAccessTile(
                        icon: Icons.favorite_rounded,
                        color: HBColors.primary,
                        label: 'My Health',
                        onTap: () => context.go(HBRoute.myHealth),
                      ),
                      _QuickAccessTile(
                        icon: Icons.description_rounded,
                        color: HBColors.indigo500,
                        label: 'Records',
                        onTap: () => context.go(HBRoute.records),
                      ),
                      _QuickAccessTile(
                        icon: Icons.groups_rounded,
                        color: HBColors.accent,
                        label: 'Family',
                        onTap: () => context.go(HBRoute.family),
                      ),
                      _QuickAccessTile(
                        icon: Icons.apps_rounded,
                        color: HBColors.teal700,
                        label: 'More',
                        onTap: () => context.go(HBRoute.more),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroGreeting extends StatelessWidget {
  const _HeroGreeting({
    required this.greeting,
    required this.firstName,
    required this.unreadCount,
    required this.medicationCount,
    required this.vitals,
    required this.onBell,
  });

  final String greeting;
  final String firstName;
  final int unreadCount;
  final int? medicationCount;
  final List<VitalsEntry>? vitals;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        HBSpacing.lg,
        HBSpacing.lg + MediaQuery.of(context).padding.top,
        HBSpacing.lg,
        HBSpacing.xxl,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: HBColors.heroGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      firstName,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
              Material(
                color: Colors.white.withValues(alpha: 0.16),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onBell,
                  child: Padding(
                    padding: const EdgeInsets.all(HBSpacing.sm + 2),
                    child: Badge(
                      isLabelVisible: unreadCount > 0,
                      label: Text('$unreadCount'),
                      backgroundColor: HBColors.accent,
                      child: const Icon(Icons.notifications_outlined, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: HBSpacing.lg),
          Container(
            padding: const EdgeInsets.only(top: HBSpacing.md),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.15))),
            ),
            child: Row(
              children: [
                Expanded(child: _SummaryStat(label: 'Medications', value: _medicationSummary())),
                Expanded(child: _SummaryStat(label: 'Latest BP', value: _bpSummary())),
                Expanded(child: _SummaryStat(label: 'BMI status', value: _bmiSummary())),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _medicationSummary() {
    final count = medicationCount;
    if (count == null) return '—';
    return '$count tracked';
  }

  VitalsEntry? get _latestWithBp {
    final list = vitals;
    if (list == null || list.isEmpty) return null;
    final withBp = list.where((v) => v.hasBloodPressure).toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    return withBp.isEmpty ? null : withBp.first;
  }

  VitalsEntry? get _latestWithBmi {
    final list = vitals;
    if (list == null || list.isEmpty) return null;
    final withBmi = list.where((v) => v.bmi != null).toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    return withBmi.isEmpty ? null : withBmi.first;
  }

  String _bpSummary() {
    final entry = _latestWithBp;
    if (entry == null) return '—';
    return '${entry.systolic}/${entry.diastolic}';
  }

  String _bmiSummary() {
    final entry = _latestWithBmi;
    if (entry == null) return '—';
    final (label, _) = VitalClassifiers.bmi(entry.bmi!);
    return '${entry.bmi!.toStringAsFixed(1)} · $label';
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: HBTypography.caption.copyWith(color: Colors.white.withValues(alpha: 0.75)),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: HBTypography.titleMedium.copyWith(
            color: Colors.white,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _QuickAccessTile extends StatefulWidget {
  const _QuickAccessTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  State<_QuickAccessTile> createState() => _QuickAccessTileState();
}

class _QuickAccessTileState extends State<_QuickAccessTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedScale(
      scale: _pressed ? 0.96 : 1,
      duration: HBMotion.instant,
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(HBRadius.md),
          border: Border.all(color: theme.colorScheme.outline),
          boxShadow: HBShadows.card(),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(HBRadius.md),
          child: InkWell(
            borderRadius: BorderRadius.circular(HBRadius.md),
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: HBSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(HBRadius.sm),
                    ),
                    child: Icon(widget.icon, size: 19, color: widget.color),
                  ),
                  const SizedBox(width: HBSpacing.sm),
                  Expanded(
                    child: Text(
                      widget.label,
                      style: theme.textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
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
