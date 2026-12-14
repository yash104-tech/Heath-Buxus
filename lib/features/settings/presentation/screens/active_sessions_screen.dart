import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../application/settings_providers.dart';

class ActiveSessionsScreen extends ConsumerWidget {
  const ActiveSessionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(activeSessionsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Active sessions')),
      body: ListView.separated(
        padding: const EdgeInsets.all(HBSpacing.lg),
        itemCount: sessions.length,
        separatorBuilder: (_, __) => const SizedBox(height: HBSpacing.sm),
        itemBuilder: (context, index) {
          final s = sessions[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.security_outlined),
              title: Text('${s.deviceName} • ${s.location}'),
              subtitle: Text(
                s.isCurrent
                    ? 'This session'
                    : 'Signed in ${s.signedInAt.day}/${s.signedInAt.month}/${s.signedInAt.year}',
              ),
              trailing: s.isCurrent
                  ? null
                  : TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              '[DEMO] Revoking remote sessions requires a connected '
                              'backend; not performed in this build.',
                            ),
                          ),
                        );
                      },
                      child: const Text('Revoke'),
                    ),
            ),
          );
        },
      ),
    );
  }
}
