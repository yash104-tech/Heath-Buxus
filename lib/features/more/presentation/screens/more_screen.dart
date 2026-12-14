import 'package:flutter/material.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/shadow_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/staggered_fade_in.dart';
import '../../../appointments/presentation/screens/appointments_screen.dart';
import '../../../body_map/presentation/screens/body_map_screen.dart';
import '../../../health_education/presentation/screens/blog_feed_screen.dart';
import '../../../health_insights/presentation/screens/health_insights_screen.dart';
import '../../../healthcare_network/presentation/screens/provider_discovery_screen.dart';
import '../../../immunizations/presentation/screens/immunizations_screen.dart';
import '../../../insurance/presentation/screens/insurance_screen.dart';
import '../../../medical_visits/presentation/screens/medical_visits_screen.dart';
import '../../../medications/presentation/screens/medications_screen.dart';
import '../../../notifications/presentation/screens/notification_center_screen.dart';
import '../../../physical_activities/presentation/screens/physical_activities_screen.dart';
import '../../../preventive_care/presentation/screens/preventive_care_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../subscription/presentation/screens/subscription_screen.dart';

class _MoreEntry {
  const _MoreEntry(this.label, this.icon, this.builder);
  final String label;
  final IconData icon;
  final WidgetBuilder builder;
}

class _MoreGroup {
  const _MoreGroup(this.title, this.color, this.entries);
  final String title;
  final Color color;
  final List<_MoreEntry> entries;
}

/// Organized "Explore / More" hub: every module beyond the 5 primary tabs is
/// reachable from here, grouped by category, per the navigation requirement
/// that all remaining modules stay accessible with correct back-navigation.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  static final _groups = <_MoreGroup>[
    _MoreGroup(
      'Care',
      HBColors.primary,
      [
        _MoreEntry('Appointments', Icons.event_rounded, (_) => const AppointmentsScreen()),
        _MoreEntry(
          'Medical Visits',
          Icons.local_hospital_rounded,
          (_) => const MedicalVisitsScreen(),
        ),
        _MoreEntry('Medications', Icons.medication_rounded, (_) => const MedicationsScreen()),
        _MoreEntry('Immunizations', Icons.vaccines_rounded, (_) => const ImmunizationsScreen()),
      ],
    ),
    _MoreGroup(
      'Wellness',
      HBColors.accent,
      [
        _MoreEntry(
          'Physical Activities',
          Icons.directions_run_rounded,
          (_) => const PhysicalActivitiesScreen(),
        ),
        _MoreEntry(
          'Body Map',
          Icons.accessibility_new_rounded,
          (_) => const BodyMapScreen(),
        ),
        _MoreEntry('Preventive Care', Icons.shield_rounded, (_) => const PreventiveCareScreen()),
        _MoreEntry(
          'Health Insights',
          Icons.insights_rounded,
          (_) => const HealthInsightsScreen(),
        ),
      ],
    ),
    _MoreGroup(
      'Explore',
      HBColors.indigo500,
      [
        _MoreEntry(
          'Healthcare Network',
          Icons.map_rounded,
          (_) => const ProviderDiscoveryScreen(),
        ),
        _MoreEntry('Health Education', Icons.menu_book_rounded, (_) => const BlogFeedScreen()),
        _MoreEntry(
          'Notifications',
          Icons.notifications_rounded,
          (_) => const NotificationCenterScreen(),
        ),
      ],
    ),
    _MoreGroup(
      'Account',
      HBColors.teal700,
      [
        _MoreEntry('Insurance', Icons.verified_user_rounded, (_) => const InsuranceScreen()),
        _MoreEntry(
          'Subscription',
          Icons.workspace_premium_rounded,
          (_) => const SubscriptionScreen(),
        ),
        _MoreEntry('Settings', Icons.settings_rounded, (_) => const SettingsScreen()),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          for (final (gi, group) in _groups.indexed) ...[
            HBStaggerFadeIn(
              index: gi,
              child: _MoreGroupCard(group: group),
            ),
            const SizedBox(height: HBSpacing.lg),
          ],
        ],
      ),
    );
  }
}

class _MoreGroupCard extends StatelessWidget {
  const _MoreGroupCard({required this.group});

  final _MoreGroup group;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(HBRadius.lg),
        border: Border.all(color: theme.colorScheme.outline),
        boxShadow: HBShadows.card(),
      ),
      padding: const EdgeInsets.symmetric(vertical: HBSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(HBSpacing.lg, HBSpacing.sm, HBSpacing.lg, HBSpacing.xs),
            child: Text(
              group.title,
              style: theme.textTheme.labelMedium?.copyWith(
                color: group.color,
                letterSpacing: 0.4,
              ),
            ),
          ),
          for (final entry in group.entries)
            ListTile(
              leading: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: group.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(HBRadius.sm),
                ),
                child: Icon(entry.icon, size: 19, color: group.color),
              ),
              title: Text(entry.label),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () =>
                  Navigator.of(context).push(MaterialPageRoute(builder: entry.builder)),
            ),
        ],
      ),
    );
  }
}
