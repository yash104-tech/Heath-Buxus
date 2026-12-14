import 'package:flutter/material.dart';

import '../../app/theme/spacing_tokens.dart';

/// Scaffolding for a feature screen not yet built out. Used during Phase 1
/// so navigation and theming can be verified before each feature's real
/// UI lands in Phase 2+.
class HBPlaceholderScreen extends StatelessWidget {
  const HBPlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(HBSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 56,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: HBSpacing.lg),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: HBSpacing.sm),
              Text(
                'Coming in a later phase',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
