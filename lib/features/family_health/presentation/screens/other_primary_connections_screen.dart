import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../shared/models/family_member.dart';
import '../../application/family_health_providers.dart';

/// Demonstrates Information Design §7.1's Primary-to-Primary visibility:
/// each Primary user independently controls whether another Primary can
/// see their Secondary connections. In the real product the toggle below
/// would be an action in *that other Primary's own account* — it's
/// exposed here only so the mechanic is visible without a second device.
class OtherPrimaryConnectionsScreen extends ConsumerWidget {
  const OtherPrimaryConnectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final others = ref.watch(otherPrimaryUsersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Other Primary connections')),
      body: HBAsyncValueView(
        value: others,
        data: (list) => ListView(
          padding: const EdgeInsets.all(HBSpacing.lg),
          children: list
              .map((primary) => _OtherPrimaryCard(primary: primary))
              .toList(),
        ),
      ),
    );
  }
}

class _OtherPrimaryCard extends ConsumerWidget {
  const _OtherPrimaryCard({required this.primary});

  final FamilyMember primary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final secondaries = ref.watch(
      secondaryConnectionsOfProvider(primary.userId),
    );

    return HBSectionCard(
      title: primary.name,
      trailing: Switch(
        value: primary.canViewSecondaryConnections,
        onChanged: (value) => ref
            .read(familyHealthControllerProvider.notifier)
            .setOtherPrimaryVisibility(primary.userId, value),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            primary.canViewSecondaryConnections
                ? '${primary.name} has shared their family connections with you.'
                : '${primary.name} has not shared their family connections with you. '
                      '(Demo toggle above simulates them granting access.)',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: HBSpacing.md),
          HBAsyncValueView(
            value: secondaries,
            data: (list) => list.isEmpty
                ? const Text('No visible connections.')
                : Column(
                    children: list
                        .map(
                          (m) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.person_outline),
                            title: Text(m.name),
                            subtitle: Text(m.relationship),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}
