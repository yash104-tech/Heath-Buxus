import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../application/settings_providers.dart';

class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(privacyPreferencesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy')),
      body: ListView(
        padding: const EdgeInsets.all(HBSpacing.lg),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: prefs.shareAnonymizedDataForResearch,
            title: const Text('Share anonymized data for research'),
            subtitle: const Text(
              'Off by default. If enabled, de-identified usage and health trend data '
              'may be used to improve preventive-care guidance. No record that '
              'identifies you is ever shared.',
            ),
            onChanged: (v) => ref
                .read(privacyPreferencesProvider.notifier)
                .update((p) => p.copyWith(shareAnonymizedDataForResearch: v)),
          ),
        ],
      ),
    );
  }
}
