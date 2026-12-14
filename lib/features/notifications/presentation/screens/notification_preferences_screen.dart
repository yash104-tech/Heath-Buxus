import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../application/notification_providers.dart';
import '../../domain/notification_models.dart';

class NotificationPreferencesScreen extends ConsumerWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(notificationPreferencesControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notification preferences')),
      body: HBAsyncValueView(
        value: prefsAsync,
        data: (prefs) {
          return ListView(
            padding: const EdgeInsets.all(HBSpacing.lg),
            children: [
              for (final category in NotificationCategory.values) ...[
                Text(
                  category.label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: HBSpacing.xs),
                for (final channel in NotificationChannel.values)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(channel.label),
                    value: prefs.isEnabled(category, channel),
                    onChanged: (_) => ref
                        .read(
                          notificationPreferencesControllerProvider.notifier,
                        )
                        .toggle(category, channel),
                  ),
                const SizedBox(height: HBSpacing.lg),
              ],
            ],
          );
        },
      ),
    );
  }
}
