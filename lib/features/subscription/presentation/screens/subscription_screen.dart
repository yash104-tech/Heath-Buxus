import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../shared/services/subscription_service.dart';
import '../../application/billing_providers.dart';
import 'demo_checkout_screen.dart';

/// Plan comparison + upgrade/downgrade entry point. Reads/writes through
/// the app-wide [subscriptionStateProvider] so every other module's
/// entitlement checks (OCR, cross-device sync, family slots) react to
/// plan changes made here.
class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscription = ref.watch(subscriptionStateProvider);
    final billingHistory = ref.watch(billingHistoryProvider);
    final isCloud = subscription.isCloud;

    return Scaffold(
      appBar: AppBar(title: const Text('Subscription')),
      body: ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          Row(
            children: [
              Expanded(
                child: _PlanCard(
                  title: 'Free',
                  current: !isCloud,
                  features: const [
                    'Visits, records & reminders',
                    'Medication tracking',
                    'PDF export & print',
                  ],
                ),
              ),
              const SizedBox(width: HBSpacing.md),
              Expanded(
                child: _PlanCard(
                  title: 'Cloud',
                  current: isCloud,
                  highlight: true,
                  features: [
                    'Up to ${SubscriptionState.cloudFamilySlots} family members',
                    'Blogs by health professionals',
                    'Email / SMS / print templates',
                    'Unlimited cloud storage',
                    'Cross-device sync & offline',
                    'Document OCR',
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: HBSpacing.xl),
          if (!isCloud)
            ElevatedButton(
              onPressed: () => _upgrade(context, ref),
              child: const Text('Upgrade to Cloud'),
            )
          else
            OutlinedButton(
              onPressed: () => _downgrade(context, ref),
              child: const Text('Cancel Cloud plan'),
            ),
          const SizedBox(height: HBSpacing.xl),
          Text(
            'Billing history',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: HBSpacing.sm),
          HBSectionCard(
            title: 'Demo billing history',
            trailing: const Text(
              '[DEMO DATA]',
              style: TextStyle(color: HBColors.amber500, fontSize: 11),
            ),
            child: Column(
              children: billingHistory
                  .map(
                    (entry) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(entry.description),
                      subtitle: Text(
                        '${entry.date.day}/${entry.date.month}/${entry.date.year} • '
                        '${entry.status}',
                      ),
                      trailing: Text(entry.amountLabel),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: HBSpacing.lg),
          Text(
            'No real payment gateway is connected. Billing history above is '
            'sample data, not an actual transaction record.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Future<void> _upgrade(BuildContext context, WidgetRef ref) async {
    final confirmedPaid = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const DemoCheckoutScreen()));
    if (confirmedPaid == true) {
      ref
          .read(subscriptionStateProvider.notifier)
          .update(
            (s) => SubscriptionState(
              plan: SubscriptionPlan.cloud,
              extraFamilySlotsUsed: s.extraFamilySlotsUsed,
            ),
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '[DEMO] No real transaction occurred. Plan updated locally.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _downgrade(BuildContext context, WidgetRef ref) async {
    final confirmed = await showHBConfirmDialog(
      context,
      title: 'Cancel Cloud plan?',
      message:
          "You'll lose access to document OCR and cross-device sync. Any family "
          'members beyond the free plan\'s limit will become read-only until you '
          'upgrade again.',
      confirmLabel: 'Cancel plan',
      destructive: true,
    );
    if (confirmed) {
      ref
          .read(subscriptionStateProvider.notifier)
          .update(
            (s) => SubscriptionState(
              plan: SubscriptionPlan.free,
              extraFamilySlotsUsed: s.extraFamilySlotsUsed,
            ),
          );
    }
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.features,
    this.current = false,
    this.highlight = false,
  });

  final String title;
  final List<String> features;
  final bool current;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: highlight ? HBColors.primary : HBColors.surfaceBorder,
          width: highlight ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(HBSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                if (current) ...[
                  const SizedBox(width: HBSpacing.sm),
                  const Icon(
                    Icons.check_circle,
                    size: 16,
                    color: HBColors.success,
                  ),
                ],
              ],
            ),
            const SizedBox(height: HBSpacing.md),
            ...features.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: HBSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check,
                      size: 16,
                      color: HBColors.textSecondary,
                    ),
                    const SizedBox(width: HBSpacing.xs),
                    Expanded(child: Text(f, style: theme.textTheme.bodySmall)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
