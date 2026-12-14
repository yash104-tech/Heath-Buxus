import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../application/insurance_providers.dart';
import '../../domain/insurance_models.dart';
import 'add_edit_policy_screen.dart';

class PolicyDetailScreen extends ConsumerWidget {
  const PolicyDetailScreen({super.key, required this.policy});

  final InsurancePolicy policy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final claims = ref.watch(policyClaimsProvider(policy.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(policy.planType.label),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AddEditPolicyScreen(existing: policy),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final confirmed = await showHBConfirmDialog(
                context,
                title: 'Delete policy?',
                message: 'This policy and its claim history will be permanently removed.',
                confirmLabel: 'Delete',
                destructive: true,
              );
              if (confirmed) {
                await ref
                    .read(insuranceControllerProvider.notifier)
                    .deletePolicy(policy.id);
                // ignore: use_build_context_synchronously
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(HBSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    policy.providerName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: HBSpacing.sm),
                  Text('Policy #${policy.policyNumber}'),
                  Text('Sum insured: ₹${policy.sumInsured.toStringAsFixed(0)}'),
                  Text('Premium: ₹${policy.premiumAmount.toStringAsFixed(0)}'),
                  Text(
                    'Valid: ${_fmt(policy.startDate)} – ${_fmt(policy.expiryDate)}',
                  ),
                  const SizedBox(height: HBSpacing.sm),
                  Text(
                    policy.planType.suitableFor,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: HBSpacing.xl),
          Text('Claims', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: HBSpacing.sm),
          HBAsyncValueView(
            value: claims,
            onRetry: () => ref.invalidate(policyClaimsProvider(policy.id)),
            data: (list) {
              if (list.isEmpty) {
                return const HBEmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No claims filed on this policy',
                );
              }
              return Column(
                children: list
                    .map(
                      (c) => Card(
                        child: ListTile(
                          title: Text(c.description),
                          subtitle: Text(
                            'Filed ${_fmt(c.filedDate)} · ₹${c.claimedAmount.toStringAsFixed(0)}',
                          ),
                          trailing: Text(c.status.label),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
          const SizedBox(height: HBSpacing.lg),
          OutlinedButton.icon(
            onPressed: () => _fileClaim(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('File a claim'),
          ),
        ],
      ),
    );
  }

  Future<void> _fileClaim(BuildContext context, WidgetRef ref) async {
    final descriptionController = TextEditingController();
    final amountController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('File a claim'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            TextField(
              controller: amountController,
              decoration: const InputDecoration(
                labelText: 'Claimed amount (₹)',
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final amount = double.tryParse(amountController.text) ?? 0;
    if (descriptionController.text.trim().isEmpty || amount <= 0) return;

    await ref
        .read(insuranceControllerProvider.notifier)
        .fileClaim(
          InsuranceClaim(
            id: '',
            policyId: policy.id,
            filedDate: DateTime.now(),
            description: descriptionController.text.trim(),
            claimedAmount: amount,
            status: ClaimStatus.submitted,
          ),
        );
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';
}
