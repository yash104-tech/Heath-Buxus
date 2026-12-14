import 'package:flutter/material.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';

/// Hard requirement: every Healthcare Network screen must make it
/// unmistakable that providers shown are placeholders, not a real,
/// bookable directory.
class SampleProviderBanner extends StatelessWidget {
  const SampleProviderBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(HBSpacing.md),
      margin: const EdgeInsets.all(HBSpacing.lg),
      decoration: BoxDecoration(
        color: HBColors.amber500.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: HBColors.amber500.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: HBColors.amber500, size: 20),
          const SizedBox(width: HBSpacing.sm),
          Expanded(
            child: Text(
              'Sample listing for UI preview — not a real, bookable provider.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: HBColors.amber500,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
