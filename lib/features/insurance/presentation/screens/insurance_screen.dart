import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/status_indicator.dart';
import '../../application/insurance_providers.dart';
import '../../domain/insurance_models.dart';
import 'add_edit_policy_screen.dart';
import 'policy_detail_screen.dart';

class InsuranceScreen extends ConsumerWidget {
  const InsuranceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final policies = ref.watch(insurancePoliciesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insurance'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.lg),
            child: HBDemoDataBadge(),
          ),
        ],
      ),
      body: HBAsyncValueView(
        value: policies,
        onRetry: () => ref.invalidate(insurancePoliciesProvider),
        data: (list) {
          if (list.isEmpty) {
            return HBEmptyState(
              icon: Icons.shield_outlined,
              title: 'No insurance policies yet',
              actionLabel: 'Add policy',
              onAction: () => _openAdd(context),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(HBSpacing.lg),
            itemCount: list.length,
            itemBuilder: (context, index) => _PolicyTile(policy: list[index]),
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
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const AddEditPolicyScreen()));
  }
}

class _PolicyTile extends StatelessWidget {
  const _PolicyTile({required this.policy});

  final InsurancePolicy policy;

  HBStatusLevel get _statusLevel {
    final days = policy.daysUntilExpiry;
    if (days < 0) return HBStatusLevel.alert;
    if (days <= 15) return HBStatusLevel.alert;
    if (days <= 60) return HBStatusLevel.caution;
    return HBStatusLevel.normal;
  }

  String get _statusLabel {
    final days = policy.daysUntilExpiry;
    if (days < 0) return 'Expired';
    if (days <= 60) return 'Expires in $days days';
    return 'Active';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text('${policy.planType.label} — ${policy.providerName}'),
        subtitle: Text(
          'Policy #${policy.policyNumber}\nSum insured: ₹${policy.sumInsured.toStringAsFixed(0)}',
        ),
        isThreeLine: true,
        trailing: HBStatusChip(label: _statusLabel, level: _statusLevel),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PolicyDetailScreen(policy: policy)),
        ),
      ),
    );
  }
}
