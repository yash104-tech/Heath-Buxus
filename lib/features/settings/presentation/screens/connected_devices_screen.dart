import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../application/settings_providers.dart';

class ConnectedDevicesScreen extends ConsumerWidget {
  const ConnectedDevicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(connectedDevicesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Connected devices')),
      body: ListView.separated(
        padding: const EdgeInsets.all(HBSpacing.lg),
        itemCount: devices.length,
        separatorBuilder: (_, __) => const SizedBox(height: HBSpacing.sm),
        itemBuilder: (context, index) {
          final d = devices[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.devices_outlined),
              title: Text(d.name),
              subtitle: Text(
                d.isCurrent
                    ? 'Active now'
                    : 'Last active ${d.lastActive.day}/${d.lastActive.month}/${d.lastActive.year}',
              ),
              trailing: d.isCurrent
                  ? null
                  : TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              '[DEMO] Remote sign-out requires a connected backend; '
                              'not performed in this build.',
                            ),
                          ),
                        );
                      },
                      child: const Text('Sign out'),
                    ),
            ),
          );
        },
      ),
    );
  }
}
