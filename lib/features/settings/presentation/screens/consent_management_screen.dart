import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../application/settings_providers.dart';

class ConsentManagementScreen extends ConsumerWidget {
  const ConsentManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consents = ref.watch(consentRecordsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Consent management')),
      body: ListView.separated(
        padding: const EdgeInsets.all(HBSpacing.lg),
        itemCount: consents.length,
        separatorBuilder: (_, __) => const SizedBox(height: HBSpacing.md),
        itemBuilder: (context, index) {
          final c = consents[index];
          return Card(
            child: SwitchListTile(
              value: c.granted,
              title: Text(c.title),
              subtitle: Text(
                '${c.description}\nGranted ${c.grantedAt.day}/${c.grantedAt.month}/${c.grantedAt.year}',
              ),
              isThreeLine: true,
              onChanged: (v) =>
                  ref.read(consentRecordsProvider.notifier).setGranted(c.id, v),
            ),
          );
        },
      ),
    );
  }
}
