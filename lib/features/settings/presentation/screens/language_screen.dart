import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/settings_providers.dart';

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(languageProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Language')),
      body: ListView(
        children: AppLanguage.values
            .map(
              (lang) => RadioListTile<AppLanguage>(
                value: lang,
                groupValue: selected,
                title: Text(lang.label),
                onChanged: (v) =>
                    ref.read(languageProvider.notifier).state = v!,
              ),
            )
            .toList(),
      ),
    );
  }
}
