import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/staggered_fade_in.dart';
import '../../../../shared/models/health_profile.dart';
import '../../../../shared/services/profile_service.dart';
import '../../../immunizations/presentation/screens/immunizations_screen.dart';
import '../../../insurance/presentation/screens/insurance_screen.dart';
import '../../../physical_activities/presentation/screens/physical_activities_screen.dart';
import '../../application/personal_health_providers.dart';
import '../../domain/vital_classifiers.dart';
import '../widgets/vitals_trend_chart.dart';
import 'add_vitals_screen.dart';
import 'conditions_screen.dart';
import 'medical_contacts_screen.dart';
import 'personal_details_screen.dart';

/// Orchestrating screen for the My Health tab. Links out to Personal
/// Details, Vitals, Conditions/History/Allergies/Habits and Medical
/// Contacts, plus Immunizations, Insurance and Physical Activities,
/// which are separate feature modules shown here only as shortcuts.
class MyHealthScreen extends ConsumerWidget {
  const MyHealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    final vitals = ref.watch(vitalsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Health'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.md),
            child: HBDemoDataBadge(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          HBStaggerFadeIn(
            index: 0,
            child: HBSectionCard(
              title: 'Personal Details',
              icon: Icons.badge_rounded,
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PersonalDetailsScreen()),
              ),
              child: Text(
                '${profile.fullName} • ${profile.age ?? '—'} yrs • '
                '${profile.bloodGroup?.label ?? 'Blood group not set'}',
              ),
            ),
          ),
          const SizedBox(height: HBSpacing.lg),
          HBStaggerFadeIn(
            index: 1,
            child: HBSectionCard(
              title: 'Clinical Vitals',
              icon: Icons.monitor_heart_rounded,
              iconColor: HBColors.accent,
              trailing: IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddVitalsScreen()),
                ),
              ),
              child: HBAsyncValueView(
                value: vitals,
                skeletonItemCount: 1,
                data: (entries) {
                  if (entries.isEmpty) {
                    return const Text('No vitals logged yet.');
                  }
                  final latest = entries.last;
                  final bmiInfo = latest.bmi == null ? null : VitalClassifiers.bmi(latest.bmi!);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (bmiInfo != null)
                        Text('Latest BMI: ${latest.bmi!.toStringAsFixed(1)} (${bmiInfo.$1})'),
                      if (latest.hasBloodPressure)
                        Text('Latest BP: ${latest.systolic}/${latest.diastolic} mmHg'),
                      const SizedBox(height: HBSpacing.md),
                      if (entries.where((e) => e.hasBloodPressure).length >= 2)
                        SizedBox(height: 160, child: BloodPressureTrendChart(entries: entries)),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: HBSpacing.lg),
          HBStaggerFadeIn(
            index: 2,
            child: HBSectionCard(
              title: 'Conditions, History, Allergies & Habits',
              icon: Icons.fact_check_rounded,
              iconColor: HBColors.indigo500,
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ConditionsScreen()),
              ),
              child: const Text(
                'Known conditions, family medical history, allergies and lifestyle habits.',
              ),
            ),
          ),
          const SizedBox(height: HBSpacing.lg),
          HBStaggerFadeIn(
            index: 3,
            child: HBSectionCard(
              title: 'Medical Contacts',
              icon: Icons.contact_phone_rounded,
              iconColor: HBColors.teal700,
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MedicalContactsScreen()),
              ),
              child: const Text('Family doctor, preferred hospital and preferred doctors.'),
            ),
          ),
          const SizedBox(height: HBSpacing.xl),
          Text('More in My Health', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: HBSpacing.md),
          HBStaggerFadeIn(
            index: 4,
            child: _ShortcutTile(
              icon: Icons.vaccines_rounded,
              color: HBColors.primary,
              label: 'Immunizations',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ImmunizationsScreen()),
              ),
            ),
          ),
          const SizedBox(height: HBSpacing.sm),
          HBStaggerFadeIn(
            index: 5,
            child: _ShortcutTile(
              icon: Icons.verified_user_rounded,
              color: HBColors.teal700,
              label: 'Insurance',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const InsuranceScreen()),
              ),
            ),
          ),
          const SizedBox(height: HBSpacing.sm),
          HBStaggerFadeIn(
            index: 6,
            child: _ShortcutTile(
              icon: Icons.directions_run_rounded,
              color: HBColors.accent,
              label: 'Physical Activities',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PhysicalActivitiesScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(HBRadius.lg),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HBRadius.lg)),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(HBRadius.sm),
          ),
          child: Icon(icon, size: 19, color: color),
        ),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
